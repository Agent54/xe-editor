images size, used by, delete, layers

volumes size used by, delete, browse

builds and build history duratino status

networks: used by, status, created, delte, type

ports, images for projects/services

resource charts

layer status file changes vs baseimage, commit features

tooltip cards:
    homepage-homepage-1 (3f29cd7f2d64)
    Image
    homepage-homepage (2bf6cdede29b)

    Ports
    5175 ➔ 5175 tcp
    Volumes
    None

    Networks
    homepage_default

disable opencode lsp?   "lsp": {}

sidebar styles vscode for excluded files!

deno 
Unix socket and vsock proxy support via environment variable: You can now enable parsing Unix socket and vsock proxies for the fetch API with environment variables. (#30377)


swap random button order for permissino requests

ZERO TRUST APPS, Start from existing apps and change what you want

sengu - japenese transfer of shrine

evil corp - extension to flag vercel, google, meta, instagram etc affiliation

colima: add
docker:
  features:
    buildkit: true
  builder:
    gc:
      enabled: true
      policy:
        - reservedSpace: "5GB"
          keepDuration: ["168h"]
          filter:
            - "type=source.local,type=exec.cachemount,type=source.git.checkout"
        - reservedSpace: "20GB"
          keepDuration: ["1440h"]
        - reservedSpace: "30GB"
        - reservedSpace: "30GB"
          all: true
