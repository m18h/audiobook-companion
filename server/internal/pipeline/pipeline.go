// Package pipeline is the server's job scheduler: a single goroutine that
// runs the per-chapter DAG (download → transcribe → extract → images) one
// job at a time over the SQLite queue, with retries, pause/resume, and a
// live activity line.
package pipeline

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"os"
	"path/filepath"
	"sort"
	"sync"
	"time"

	"diorama/server/internal/abs"
	"diorama/server/internal/images"
	"diorama/server/internal/store"
)

// Steps executes one job of each type (RealSteps in production; fakes in
// tests). activity sets the live status line.
type Steps interface {
	Download(ctx context.Context, job store.Job, activity func(string)) error
	Transcribe(ctx context.Context, job store.Job, activity func(string)) error
	Extract(ctx context.Context, job store.Job, activity func(string)) error
	Images(ctx context.Context, job store.Job, activity func(string)) error
}

// ItemSource fetches ABS item detail with the server's key.
type ItemSource interface {
	Item(ctx context.Context, itemID string) (abs.ItemDetail, error)
}

var (
	ErrNoAudio        = errors.New("this book has no audio files")
	ErrImagesDisabled = errors.New("image generation is disabled on this server")
)

const (
	maxAttempts     = 3
	rateLimitPause  = 30 * time.Second
	settingPaused   = "pipeline.paused"
	defaultArtStyle = images.StyleStorybook
)

// typePriority: cheap text companions first (the core value), then
// downloads, then long transcriptions, art last (paid per image) — a
// paused/abandoned book has spent as little as possible.
var typePriority = map[string]int{
	store.JobExtract:    0,
	store.JobDownload:   1,
	store.JobTranscribe: 2,
	store.JobImages:     3,
}

// predecessor of each job type within the same chapter.
var predecessor = map[string]string{
	store.JobTranscribe: store.JobDownload,
	store.JobExtract:    store.JobTranscribe,
	store.JobImages:     store.JobExtract, // art needs summary + entities
}

type running struct {
	job    store.Job
	ctx    context.Context
	cancel context.CancelFunc
	done   chan struct{}
}

type Service struct {
	st            *store.Store
	steps         Steps
	items         ItemSource
	hasKey        bool
	imagesEnabled bool
	dataDir       string
	log           *slog.Logger

	// Sleep waits between retries (overridable in tests).
	Sleep func(ctx context.Context, d time.Duration) error

	// sched serializes "pick next job" against admin mutations (enqueue,
	// wipe) so a wipe never races the loop starting a job of that book.
	sched sync.Mutex

	mu       sync.Mutex
	paused   bool
	activity *string
	cur      *running

	wake chan struct{}
}

type Options struct {
	Store         *store.Store
	Steps         Steps
	Items         ItemSource
	HasGeminiKey  bool
	ImagesEnabled bool
	DataDir       string
	Log           *slog.Logger
}

func New(o Options) *Service {
	return &Service{
		st: o.Store, steps: o.Steps, items: o.Items, hasKey: o.HasGeminiKey, imagesEnabled: o.ImagesEnabled,
		dataDir: o.DataDir, log: o.Log, Sleep: sleepCtx, wake: make(chan struct{}, 1),
	}
}

// Boot runs crash recovery: orphaned running jobs → pending, failed jobs
// re-armed (a restart often means changed conditions), waitingKey released
// when a key is configured; restores the persisted pause flag.
func (s *Service) Boot(ctx context.Context) error {
	if err := s.st.ResetOrphanedJobs(ctx); err != nil {
		return err
	}
	if err := s.st.ResetFailedJobs(ctx); err != nil {
		return err
	}
	if s.hasKey {
		if err := s.st.ReleaseWaitingKeyJobs(ctx); err != nil {
			return err
		}
	}
	v, _, err := s.st.Setting(ctx, settingPaused)
	if err != nil {
		return err
	}
	s.mu.Lock()
	s.paused = v == "true"
	s.mu.Unlock()
	return nil
}

// Run is the scheduler loop; it returns when ctx ends.
func (s *Service) Run(ctx context.Context) {
	s.Pump()
	for {
		select {
		case <-ctx.Done():
			return
		case <-s.wake:
		}
		s.drain(ctx)
	}
}

// Pump wakes the loop; safe to call anytime.
func (s *Service) Pump() {
	select {
	case s.wake <- struct{}{}:
	default:
	}
}

// --- state for /api/status ---------------------------------------------------

func (s *Service) Paused() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.paused
}

// Activity is the live human-readable line, nil when idle.
func (s *Service) Activity() *string {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.activity
}

func (s *Service) setActivity(line string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if line == "" {
		s.activity = nil
	} else {
		s.activity = &line
	}
}

func (s *Service) SetPaused(ctx context.Context, paused bool) error {
	if err := s.st.SetSetting(ctx, settingPaused, fmt.Sprint(paused)); err != nil {
		return err
	}
	s.mu.Lock()
	s.paused = paused
	s.mu.Unlock()
	if !paused {
		s.Pump()
	}
	return nil
}

// --- enqueueing ----------------------------------------------------------------

func (s *Service) jobTypes() []string {
	if s.imagesEnabled {
		return store.JobOrder
	}
	return store.JobOrder[:3]
}

// ChaptersFromItem maps ABS item detail to chapters: chapter == file when
// the counts line up (ABS derives chapters from files); otherwise one
// synthesized chapter per file from cumulative durations.
func ChaptersFromItem(d abs.ItemDetail) []store.Chapter {
	files := d.AudioFiles
	out := make([]store.Chapter, 0, len(files))
	if len(d.Chapters) > 0 && len(d.Chapters) == len(files) {
		for i, f := range files {
			c := d.Chapters[i]
			out = append(out, store.Chapter{Idx: i, Title: c.Title, StartMs: c.StartMs, EndMs: c.EndMs, AudioIno: new(f.Ino)})
		}
		return out
	}
	var offset int64
	for i, f := range files {
		out = append(out, store.Chapter{Idx: i, Title: fmt.Sprintf("Part %d", i+1), StartMs: offset, EndMs: offset + f.DurationMs, AudioIno: new(f.Ino)})
		offset += f.DurationMs
	}
	return out
}

// Process enqueues a book: insert-or-ignore chapters and jobs; an existing
// book's failed jobs are re-armed. artStyle "" keeps the stored style.
func (s *Service) Process(ctx context.Context, bookID, artStyle string) error {
	chapters, err := s.st.Chapters(ctx, bookID)
	if err != nil {
		return err
	}
	var item *abs.ItemDetail
	if len(chapters) == 0 {
		d, err := s.items.Item(ctx, bookID)
		if err != nil {
			return err
		}
		if chapters = ChaptersFromItem(d); len(chapters) == 0 {
			return ErrNoAudio
		}
		item = &d
	}

	s.sched.Lock()
	defer s.sched.Unlock()
	created, err := s.st.EnsureBook(ctx, bookID, orDefault(artStyle))
	if err != nil {
		return err
	}
	if !created && artStyle != "" {
		if err := s.st.SetArtStyle(ctx, bookID, artStyle); err != nil {
			return err
		}
	}
	if err := s.enqueueLocked(ctx, bookID, chapters, item); err != nil {
		return err
	}
	if _, err := s.st.RearmFailedJobs(ctx, bookID); err != nil {
		return err
	}
	s.Pump()
	return nil
}

func (s *Service) enqueueLocked(ctx context.Context, bookID string, chapters []store.Chapter, item *abs.ItemDetail) error {
	if item != nil {
		if err := s.st.UpsertLibraryBooks(ctx, []store.LibraryBook{images.LibraryRow(item.ItemSummary, "")}); err != nil {
			return err
		}
	}
	return s.st.EnqueueChapters(ctx, bookID, chapters, s.jobTypes())
}

// ReprocessAll wipes every row and file of the book (new epoch) and
// enqueues it fresh. A running job of the book is cancelled first.
func (s *Service) ReprocessAll(ctx context.Context, bookID, artStyle string) error {
	d, err := s.items.Item(ctx, bookID)
	if err != nil {
		return err
	}
	chapters := ChaptersFromItem(d)
	if len(chapters) == 0 {
		return ErrNoAudio
	}
	if artStyle == "" {
		if b, err := s.st.Book(ctx, bookID); err == nil {
			artStyle = b.ArtStyle
		}
	}

	s.sched.Lock()
	defer s.sched.Unlock()
	s.halt(bookID, "")
	if err := s.st.WipeBook(ctx, bookID, orDefault(artStyle)); err != nil {
		return err
	}
	s.removeBookFiles(bookID)
	if err := s.enqueueLocked(ctx, bookID, chapters, &d); err != nil {
		return err
	}
	s.Pump()
	return nil
}

// ReprocessImages drops the book's art (rows + files, new epoch) and
// re-arms its generateImages jobs; transcripts and entities stay.
func (s *Service) ReprocessImages(ctx context.Context, bookID, artStyle string) error {
	if !s.imagesEnabled {
		return ErrImagesDisabled
	}
	b, err := s.st.Book(ctx, bookID)
	if err != nil {
		return err
	}
	if artStyle == "" {
		artStyle = b.ArtStyle
	}
	chapters, err := s.st.Chapters(ctx, bookID)
	if err != nil {
		return err
	}

	s.sched.Lock()
	defer s.sched.Unlock()
	s.halt(bookID, store.JobImages)
	if _, err := s.st.ResetImages(ctx, bookID, artStyle); err != nil {
		return err
	}
	os.RemoveAll(filepath.Join(s.dataDir, images.BookImagesDir(bookID)))
	// Books enqueued while images were disabled have no image jobs yet.
	if err := s.st.EnqueueChapters(ctx, bookID, chapters, s.jobTypes()); err != nil {
		return err
	}
	s.Pump()
	return nil
}

// halt cancels the running job if it belongs to bookID (and, when jobType
// is set, has that type), waiting until it has stopped. Caller holds sched.
func (s *Service) halt(bookID, jobType string) {
	s.mu.Lock()
	cur := s.cur
	s.mu.Unlock()
	if cur != nil && cur.job.BookID == bookID && (jobType == "" || cur.job.Type == jobType) {
		cur.cancel()
		<-cur.done
	}
}

func (s *Service) removeBookFiles(bookID string) {
	os.RemoveAll(filepath.Join(s.dataDir, "books", bookID))
	os.RemoveAll(filepath.Join(s.dataDir, "work", bookID))
}

func orDefault(style string) string {
	if style == "" {
		return defaultArtStyle
	}
	return style
}

// --- the loop ------------------------------------------------------------------

func (s *Service) drain(ctx context.Context) {
	defer s.setActivity("")
	for ctx.Err() == nil && !s.Paused() {
		job, ok, err := s.start(ctx)
		if err != nil {
			s.log.Error("pipeline: pick next job failed", "err", err)
			if s.Sleep(ctx, 5*time.Second) != nil {
				return
			}
			continue
		}
		if !ok {
			return
		}
		backoff := s.runJob(ctx, job)
		if backoff > 0 && s.Sleep(ctx, backoff) != nil {
			return
		}
	}
}

// start picks the next runnable job and marks it running, registering it
// as current — all under sched.
func (s *Service) start(ctx context.Context) (*running, bool, error) {
	s.sched.Lock()
	defer s.sched.Unlock()
	job, ok, err := s.nextRunnableJob(ctx)
	if err != nil || !ok {
		return nil, false, err
	}
	if _, err := s.st.SetBookStatus(ctx, job.BookID, store.StatusProcessing, nil); err != nil && !errors.Is(err, store.ErrNotFound) {
		return nil, false, err
	}
	if err := s.st.SetJobState(ctx, job.ID, store.JobRunning, nil, nil); err != nil {
		return nil, false, err
	}
	jctx, cancel := context.WithCancel(ctx)
	r := &running{job: job, ctx: jctx, cancel: cancel, done: make(chan struct{})}
	s.mu.Lock()
	s.cur = r
	s.mu.Unlock()
	return r, true, nil
}

// nextRunnableJob: pending jobs ordered by type priority, then chapter,
// then updatedAt; the first whose same-chapter predecessor is done wins.
// Without a Gemini key, extraction and image jobs park in waitingKey.
func (s *Service) nextRunnableJob(ctx context.Context) (store.Job, bool, error) {
	pending, err := s.st.PendingJobs(ctx)
	if err != nil || len(pending) == 0 {
		return store.Job{}, false, err
	}
	SortJobs(pending)
	all, err := s.st.AllJobs(ctx)
	if err != nil {
		return store.Job{}, false, err
	}
	byKey := make(map[string]store.Job, len(all))
	for _, j := range all {
		byKey[jobKey(j.BookID, j.ChapterIdx, j.Type)] = j
	}
	for _, j := range pending {
		if j.State == store.JobWaitingKey {
			continue
		}
		if (j.Type == store.JobExtract || j.Type == store.JobImages) && !s.hasKey {
			if err := s.st.SetJobState(ctx, j.ID, store.JobWaitingKey, nil, nil); err != nil {
				return store.Job{}, false, err
			}
			continue
		}
		pt, has := predecessor[j.Type]
		if !has {
			return j, true, nil
		}
		if p, ok := byKey[jobKey(j.BookID, j.ChapterIdx, pt)]; ok && p.State == store.JobDone {
			return j, true, nil
		}
	}
	return store.Job{}, false, nil
}

// SortJobs orders jobs by type priority, chapter, then updatedAt.
func SortJobs(jobs []store.Job) {
	sort.SliceStable(jobs, func(a, b int) bool {
		pa, pb := prio(jobs[a].Type), prio(jobs[b].Type)
		if pa != pb {
			return pa < pb
		}
		if jobs[a].ChapterIdx != jobs[b].ChapterIdx {
			return jobs[a].ChapterIdx < jobs[b].ChapterIdx
		}
		return jobs[a].UpdatedAt < jobs[b].UpdatedAt
	})
}

func prio(t string) int {
	if p, ok := typePriority[t]; ok {
		return p
	}
	return 3
}

func jobKey(book string, ch int, typ string) string { return fmt.Sprintf("%s/%d/%s", book, ch, typ) }
