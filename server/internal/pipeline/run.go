package pipeline

import (
	"context"
	"errors"
	"fmt"
	"time"

	"companion/server/internal/gemini"
	"companion/server/internal/store"
)

// runJob executes the current job and records its outcome. Returns how
// long the loop should back off before the next job.
func (s *Service) runJob(parent context.Context, r *running) time.Duration {
	defer func() {
		r.cancel()
		s.mu.Lock()
		s.cur = nil
		s.mu.Unlock()
		close(r.done)
	}()
	job := r.job
	err := s.execute(r.ctx, job)

	// State writes must land even while shutting down.
	ctx := context.WithoutCancel(parent)
	switch {
	case err == nil:
		s.setState(ctx, job, store.JobDone, nil, nil)
		s.log.Info("job done", "book", job.BookID, "type", job.Type, "chapter", job.ChapterIdx)
		s.maybeFinishBook(ctx, job.BookID, nil)
		return 0
	case r.ctx.Err() != nil:
		// Shutdown or a reprocess halted it: not the job's fault.
		s.setState(ctx, job, store.JobPending, nil, nil)
		s.log.Info("job interrupted", "book", job.BookID, "type", job.Type, "chapter", job.ChapterIdx)
		return 0
	}

	msg := err.Error()
	if ge, ok := gemini.AsError(err); ok {
		switch {
		case ge.Auth:
			s.setState(ctx, job, store.JobWaitingKey, &msg, nil)
			return 0
		case ge.Terminal():
			// Content-policy refusal or a key without billing: neither
			// improves on retry, and auto-rewriting to dodge a filter risks
			// the user's account under Google's PUP.
			s.log.Warn("job stopped", "book", job.BookID, "type", job.Type, "chapter", job.ChapterIdx, "err", msg)
			s.fail(ctx, job, msg, job.Attempt)
			return 0
		case ge.Rate:
			s.setState(ctx, job, store.JobPending, &msg, nil)
			s.setActivity("Gemini rate limited — retrying shortly")
			return rateLimitPause
		}
	}
	return s.failOrRetry(ctx, job, msg)
}

func (s *Service) failOrRetry(ctx context.Context, job store.Job, msg string) time.Duration {
	attempt := job.Attempt + 1
	s.log.Warn("job attempt failed", "book", job.BookID, "type", job.Type, "chapter", job.ChapterIdx,
		"attempt", attempt, "err", msg)
	if attempt < maxAttempts {
		s.setState(ctx, job, store.JobPending, &msg, &attempt)
		return time.Duration(5*attempt) * time.Second
	}
	s.fail(ctx, job, msg, attempt)
	return 0
}

// fail marks the job failed, fails the downstream jobs of its chapter that
// can now never run, and settles the book if everything is terminal.
func (s *Service) fail(ctx context.Context, job store.Job, msg string, attempt int) {
	s.setState(ctx, job, store.JobFailed, &msg, &attempt)
	blocked := blockedError(job.Type)
	if err := s.st.FailDependents(ctx, job.BookID, job.ChapterIdx, job.Type, blocked); err != nil {
		s.log.Error("fail dependents", "book", job.BookID, "err", err)
	}
	s.maybeFinishBook(ctx, job.BookID, &msg)
}

// blockedError is recorded on jobs that never ran because an earlier step
// of their chapter failed. Same wording as the app's blockedJobError.
func blockedError(failedType string) string {
	step := failedType
	switch failedType {
	case store.JobDownload:
		step = "download"
	case store.JobTranscribe:
		step = "transcription"
	case store.JobExtract:
		step = "extraction"
	}
	return fmt.Sprintf("Skipped: this chapter’s %s failed", step)
}

func (s *Service) setState(ctx context.Context, job store.Job, state string, msg *string, attempt *int) {
	if err := s.st.SetJobState(ctx, job.ID, state, msg, attempt); err != nil {
		s.log.Error("set job state", "book", job.BookID, "job", job.ID, "state", state, "err", err)
	}
}

// maybeFinishBook settles the book once every job is done or failed: ready
// when all succeeded, failed (with the last error) otherwise.
func (s *Service) maybeFinishBook(ctx context.Context, bookID string, lastErr *string) {
	jobs, err := s.st.JobsOf(ctx, bookID)
	if err != nil {
		s.log.Error("settle: list jobs", "book", bookID, "err", err)
		return
	}
	if len(jobs) == 0 {
		return
	}
	anyFailed := false
	for _, j := range jobs {
		if j.State != store.JobDone && j.State != store.JobFailed {
			return
		}
		anyFailed = anyFailed || j.State == store.JobFailed
	}
	next, msg := store.StatusReady, (*string)(nil)
	if anyFailed {
		next, msg = store.StatusFailed, lastErr
	}
	prev, err := s.st.SetBookStatus(ctx, bookID, next, msg)
	if err != nil && !errors.Is(err, store.ErrNotFound) {
		s.log.Error("settle: set status", "book", bookID, "err", err)
		return
	}
	if prev != next {
		s.log.Info("book settled", "book", bookID, "status", next)
	}
}

func (s *Service) execute(ctx context.Context, job store.Job) error {
	switch job.Type {
	case store.JobDownload:
		return s.steps.Download(ctx, job, s.setActivity)
	case store.JobTranscribe:
		return s.steps.Transcribe(ctx, job, s.setActivity)
	case store.JobExtract:
		s.setActivity(fmt.Sprintf("Finding characters & places · Ch. %d", job.ChapterIdx+1))
		return s.steps.Extract(ctx, job, s.setActivity)
	case store.JobImages:
		s.setActivity(fmt.Sprintf("Drawing Ch. %d", job.ChapterIdx+1))
		return s.steps.Images(ctx, job, s.setActivity)
	default:
		return fmt.Errorf("unknown job type %q", job.Type)
	}
}

func sleepCtx(ctx context.Context, d time.Duration) error {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return ctx.Err()
	case <-t.C:
		return nil
	}
}
