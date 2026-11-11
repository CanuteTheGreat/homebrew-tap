class Geesefs < Formula
  desc "High-performance FUSE filesystem for S3/B2-compatible object storage (goofys fork)"
  homepage "https://github.com/yandex-cloud/geesefs"
  url "https://github.com/yandex-cloud/geesefs/archive/refs/tags/v0.43.9.tar.gz"
  sha256 "beee3771a2bbe652c49f9e8048b4f3e1ef2f606432d496e8de574c9355cb2dee"
  license "Apache-2.0"

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.Version=#{version}")
  end

  def caveats
    <<~EOS
      geesefs needs a FUSE implementation on macOS. This tap does not install one;
      use FUSE-T (brew install --cask macos-fuse-t/homebrew-cask/fuse-t).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/geesefs --version 2>&1")
  end
end
