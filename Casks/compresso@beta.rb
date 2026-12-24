# AUTO-GENERATED FILE. DO NOT EDIT!
cask "compresso@beta" do
  version "5.0.0-beta.1"

  on_arm do
    url "https://github.com/codeforreal1/compressO/releases/download/#{version}/CompressO_#{version}_aarch64.dmg"
    sha256 "b51c2319100a691428fabc40c4f73f27f34c45752d09f95c550ad30e4888242e"
  end

  on_intel do
    url "https://github.com/codeforreal1/compressO/releases/download/#{version}/CompressO_#{version}_x64.dmg"
    sha256 "a54784a431779c3633bb9f39f7388f70cb2d85094fed14a936e86a0bd58c506c"
  end

  name "CompressO"
  desc "Compress any video/image into a tiny size"
  homepage "https://github.com/codeforreal1/compressO"

  conflicts_with cask: "compresso"
  depends_on macos: :ventura # macOS 13 or newer

  # Clears the quarantine flag macOS adds to downloaded apps
  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-cr", "{{appdir}}/CompressO.app"],
        must_succeed:   false,
        writable_paths: ["CompressO.app"],
        writable_base:  :appdir
  end

  app "CompressO.app"
  # The command line tool (4.1.0 and later), as `compresso`; inside the app it is `compresso-cli`,
  # as `compresso` would clash with the app's `compressO` on a case-insensitive disk
  binary "#{appdir}/CompressO.app/Contents/MacOS/compresso-cli", target: "compresso"

  zap trash: [
    "~/Library/Application Support/com.compresso.app",
    "~/Library/Caches/com.compresso.app",
    "~/Library/Preferences/com.compresso.app.plist",
    "~/Library/Saved Application State/com.compresso.app.savedState",
  ]
end
