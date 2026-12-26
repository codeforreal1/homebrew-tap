# AUTO-GENERATED FILE. DO NOT EDIT!
cask "compresso@beta" do
  version "5.0.0-beta.2"

  on_arm do
    url "https://github.com/codeforreal1/compressO/releases/download/#{version}/CompressO_#{version}_aarch64.dmg"
    sha256 "dc1255133639094803a35e44baceaf9cf062801d6be44d7f32d95d242613c3ef"
  end

  on_intel do
    url "https://github.com/codeforreal1/compressO/releases/download/#{version}/CompressO_#{version}_x64.dmg"
    sha256 "cd93afaf776a4eed9fbeb86a6b800841cd8b4b17aa222d064e3be7e92bd6eab0"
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
