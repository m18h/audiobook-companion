# The Companion server on a Kanea node (https://m18h.github.io/kanea/), next to
# an Audiobookshelf service in the same project. Copy to kanea.hcl (gitignored)
# and set the domain, data path and network for your node.
#
# Secrets live in Kanea's store, written once with
#
#   kanea secret put media/audiobook-companion-abs-api-key
#   kanea secret put media/audiobook-companion-gemini-api-key
#
# Preview, then apply:  kanea plan kanea.hcl  /  kanea run kanea.hcl
# New version:          kanea deploy media/audiobook-companion <image>@<digest>

spec_version = 1

project "media" {
  description = "Media stack"
}

# Books in progress, the database and generated art. Must belong to uid 10001.
storage "audiobook-companion-data" {
  type = "host"
  path = "/apps/audiobook-companion"
}

service "audiobook-companion" {
  project   = "media"
  hardening = "restricted"

  task "app" {
    image            = "ghcr.io/m18h/audiobook-companion-server:0.1.0"
    read_only_rootfs = true

    user {
      uid = 10001
      gid = 10001
    }

    # Kanea mounts each secret as a file and sets the variable to its path.
    env = {
      COMPANION_ABS_URL             = "http://audiobookshelf:80"
      COMPANION_ABS_API_KEY_FILE    = "secret:media/audiobook-companion-abs-api-key"
      COMPANION_GEMINI_API_KEY_FILE = "secret:media/audiobook-companion-gemini-api-key"
      COMPANION_TRANSCRIBER         = "gemini"
    }

    # ffmpeg is the only heavy part; leave two cores for the video apps.
    resources {
      cpu    = 2000
      memory = 512
    }
  }

  network {
    port "http" { container = 8484 }

    # Also at http://<node>:8484, for devices that can't look the name up.
    publish "http" {
      host = 8484
      ip_restriction { allow = ["192.168.1.0/24"] }
    }
  }

  expose {
    domains = ["audiobook-companion.example.com"]
    port    = "http"
    tls { mode = "plaintext" }
  }

  volume "data" {
    storage    = "audiobook-companion-data"
    mount_path = "/data"
  }

  health_check "http" {
    type     = "http"
    path     = "/healthz"
    port     = "http"
    interval = "30s"
    failures = 3
  }

  # One database, one writer: stop the old copy before starting the new one.
  update { strategy = "replace" }
}
