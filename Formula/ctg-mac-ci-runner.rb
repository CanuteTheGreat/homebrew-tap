class CtgMacCiRunner < Formula
  desc "Forgejo CI runner for a personal Mac: only on the home LAN (not VPN), on AC, idle"
  homepage "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap"
  url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Resources/ctg-mac-ci-runner-1.0.5.tar.gz"
  sha256 "5b664a403c67c7000e0a5de6bf6cb790143cc6f397aa353f886cb384b9423596"
  license "Apache-2.0"

  depends_on "forgejo-runner"
  depends_on "lima"
  depends_on :macos

  def install
    bin.install Dir["bin/*"]
    libexec.install Dir["libexec/*"]
    prefix.install "vm", "test", "README.md"
    (etc/"ctg-mac-ci").mkpath
    (etc/"ctg-mac-ci/gate.conf").write(File.read("etc/gate.conf")) unless (etc/"ctg-mac-ci/gate.conf").exist?
  end

  # One launchd job: the daemon polls the gate and starts/drains the runners itself. It holds no power
  # assertion, so it never keeps the Mac awake. The registration token is NOT part of this formula
  # (/usr/local/etc/ctg-mac-ci/registration-token, root:wheel 600, read via sudo -n).
  service do
    run [opt_bin/"ctg-mac-ci-daemon", "run"]
    keep_alive true
    run_type :immediate
    process_type :background
    nice 10
    throttle_interval 15
    environment_variables PATH: std_service_path_env
    log_path var/"log/ctg-mac-ci-daemon.log"
    error_log_path var/"log/ctg-mac-ci-daemon.log"
  end

  def caveats
    <<~EOS
      Gate and sizing: #{etc}/ctg-mac-ci/gate.conf (pinned home router MAC, idle minutes, VM size)
      Registration token (not managed here): ctg-mac-ci-token-fetch <one-shot URL> stores it root:wheel 600.
      Start: brew services start ctg-mac-ci-runner     Check: ctg-mac-ci-daemon status
      Labels offered: macos-arm64 (native), arm64 + linux-arm64 (Lima VM per job, VM_SLOTS=2 at once; never linux-any).
    EOS
  end

  test do
    system "sh", "#{opt_prefix}/test/test-gate.sh"
    system "sh", "#{opt_prefix}/test/test-register.sh"
    system "sh", "#{opt_prefix}/test/test-slots.sh"
  end
end
