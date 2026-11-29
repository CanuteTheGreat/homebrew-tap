class CtgMacCiRunner < Formula
  desc "Forgejo CI runner VMs for a personal Mac: only at home, on AC, screen locked; all work in VMs"
  homepage "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap"
  url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Resources/ctg-mac-ci-runner-1.1.9.tar.gz"
  sha256 "413d79ca1e5855cae0a2601d4fe7e9b1f0000c760b95548e5a261a5ecc311554"
  license "Apache-2.0"

  depends_on "forgejo-runner"
  depends_on "lima"
  depends_on "openai/tools/tart"
  depends_on :macos

  def install
    bin.install Dir["bin/*"]
    libexec.install Dir["libexec/*"]
    prefix.install "vm", "test", "README.md"
    (etc/"ctg-mac-ci").mkpath
    conf = etc/"ctg-mac-ci/gate.conf"
    # a 1.0.x conf (idle-minutes gate, 60 s polls) is replaced; the pinned home-router MAC is the same in the new one
    File.write(conf, File.read("etc/gate.conf")) if !conf.exist? || conf.read.include?("IDLE_MIN")
  end

  # One launchd job: the daemon polls the gate (15 s idle / 5 s running) and starts, freezes or cancels the VM runners itself. It holds a
  # caffeinate -i only while a job runs and the gate holds, so it never keeps the Mac awake otherwise. The registration token is NOT part of this formula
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
      Labels offered: macos-arm64 + macos-xcode-arm64 (Tart macOS VM with Xcode per job), VM_LABELS from gate.conf (default arm64 + linux-arm64; Lima VM per job, VM_SLOTS at once).
      Everything lives in #{var}/ctg-mac-ci (VMs, caches, runner identities); remove it with: ctg-mac-ci-daemon purge
    EOS
  end

  test do
    system "sh", "#{opt_prefix}/test/test-gate.sh"
    system "sh", "#{opt_prefix}/test/test-register.sh"
    system "sh", "#{opt_prefix}/test/test-daemon.sh"
    system "sh", "#{opt_prefix}/test/test-qos.sh"
  end
end
