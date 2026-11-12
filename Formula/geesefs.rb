class Geesefs < Formula
  desc "High-performance FUSE filesystem for S3/B2-compatible object storage (goofys fork)"
  homepage "https://github.com/yandex-cloud/geesefs"
  url "https://github.com/yandex-cloud/geesefs/archive/refs/tags/v0.43.9.tar.gz"
  sha256 "beee3771a2bbe652c49f9e8048b4f3e1ef2f606432d496e8de574c9355cb2dee"
  license "Apache-2.0"

  depends_on "go" => :build
  depends_on :macos

  # Adds a `fuset` build tag: mount through the cgofuse frontend (the one
  # used for Windows/WinFsp) on FUSE-T instead of jacobsa/fuse, which needs
  # the macFUSE kernel extension. Also on the Forgejo fork, branch darwin-fuse-t.
  patch do
    url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Patches/geesefs-0.43.9-fuset.patch"
    sha256 "107708fef040c69a6c69076b9b69ced8e6bef5306d0476296ef5fd5d4af5c0dd"
  end

  def install
    # cgofuse dlopens /usr/local/lib/libfuse-t.dylib at run time and only
    # needs the FUSE-T headers at build time (/usr/local/include/fuse).
    odie "FUSE-T is required: brew install --cask macos-fuse-t/cask/fuse-t" unless File.exist?("/usr/local/include/fuse/fuse.h")

    ENV["CGO_ENABLED"] = "1"
    system "go", "build", "-tags", "fuset", *std_go_args(ldflags: "-s -w -X main.Version=#{version}")
  end

  def caveats
    <<~EOS
      Built with the cgofuse frontend on FUSE-T (no kernel extension, no macFUSE).
      FUSE-T must be installed first:
        brew install --cask macos-fuse-t/cask/fuse-t
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/geesefs --version 2>&1")
  end
end
