# Contributing

## Develop

```sh
swift build
swift test
```

Xcode opens `Package.swift` directly, there is no separate project file.

## Recording the demo

`demo/record.sh` records `demo/demo.gif` with [VHS](https://github.com/charmbracelet/vhs), using a
calendar made up for it so that no real event shows. Its first lines say what to set up.

## Releasing

1. Bump `version` in `Sources/lical/main.swift` and commit it.
2. Tag and push:
   ```sh
   git tag v1.2.3 && git push origin v1.2.3
   ```

The release workflow does the rest. It refuses a tag that `--version` disagrees with, runs the
tests and the release build, checksums the source tarball, rewrites `url` and `sha256` in
`Formula/lical.rb` on main, and cuts the GitHub release with the formula attached.

The formula still has to reach the tap. Set a `HOMEBREW_TAP_TOKEN` secret holding a token with
write access to `tonyli508/homebrew-tap` and the workflow pushes it there as well, otherwise
copy `Formula/lical.rb` across by hand.

Then check it installs:

```sh
brew install --build-from-source tonyli508/tap/lical
brew test tonyli508/tap/lical
brew audit --strict --online tonyli508/tap/lical
```

The formula lets SwiftPM fetch swift-argument-parser while it builds. That is fine for a
personal tap, but homebrew-core would want the dependency vendored as a `resource` block, on
top of its notability rules.
