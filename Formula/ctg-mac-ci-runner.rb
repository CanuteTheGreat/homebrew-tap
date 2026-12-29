class CtgMacCiRunner < Formula
  desc "Forgejo CI runner VMs for a personal Mac: at home, on AC, not while a game runs; slots follow free resources; all work in VMs"
  homepage "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap"
  url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Resources/ctg-mac-ci-runner-1.1.22.tar.gz"
  sha256 "c453ac80e1cdae676d49318cf1c940f85e4b2278f0aa782c94f9a33b1e4670a8"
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
    # a conf without CONF_REV=2 (1.0.x idle-minutes gate, 1.1.x lock gate with a fixed VM_SLOTS) is replaced by the 1.1.11 one; the pinned home-router MAC and any
    # custom VM_LABELS / MAC_IMAGE are carried over, the old file is kept as gate.conf.pre-1.1.11
    if !conf.exist? || !conf.read.include?("CONF_REV=2")
      fresh = File.read("etc/gate.conf")
      if conf.exist?
        old = conf.read
        %w[HOME_GW_MAC VM_LABELS].each do |k|
          m = old.match(/^#{k}=(\S+)/)
          fresh = fresh.sub(/^#{k}=\S+/, "#{k}=#{m[1]}") if m
        end
        m = old.match(/^MAC_IMAGE=(\S+)/)
        fresh = fresh.sub(/^# MAC_IMAGE=\S+/, "MAC_IMAGE=#{m[1]}") if m
        FileUtils.cp conf, "#{conf}.pre-1.1.11"
      end
      File.write(conf, fresh)
    end
  end

  # One launchd job: the daemon polls the gate (15 s idle / 5 s running) and starts, freezes or cancels the VM runners itself; Linux slots follow free memory/CPU. It holds a
  # caffeinate -i only while a job runs and the gate holds, so it never keeps the Mac awake otherwise. The registration token is NOT part of this formula
  # (/usr/local/etc/ctg-mac-ci/registration-token, root:wheel 600, read via sudo -n).
  service do
    run [opt_bin/"ctg-mac-ci-daemon", "run"]
    keep_alive true
    run_type :immediate
    process_type :background
    restart_delay 15
    environment_variables PATH: std_service_path_env
    log_path var/"log/ctg-mac-ci-daemon.log"
    error_log_path var/"log/ctg-mac-ci-daemon.log"
  end

  def caveats
    <<~EOS
      Gate and sizing: #{etc}/ctg-mac-ci/gate.conf (pinned home router MAC, memory floor, slot limits, VM size)
      Back off: ctg-mac-ci pause [HOURS] (default 4, max 6) | resume | status. Games (Steam, DOSBox, GeForce NOW) pause agent work by themselves.
      Registration token (not managed here): ctg-mac-ci-token-fetch <one-shot URL> stores it root:wheel 600.
      Start: brew services start ctg-mac-ci-runner     Check: ctg-mac-ci-daemon status
      Labels offered: macos-arm64 + macos-xcode-arm64 (Tart macOS VM with Xcode per job), VM_LABELS from gate.conf (default arm64 + linux-arm64; Lima VM per job; the number of slots follows free memory and CPU, up to SLOTS_MAX).
      Everything lives in #{var}/ctg-mac-ci (VMs, caches, runner identities); remove it with: ctg-mac-ci-daemon purge
    EOS
  end

  test do
    system "sh", "#{opt_prefix}/test/test-gate.sh"
    system "sh", "#{opt_prefix}/test/test-register.sh"
    system "sh", "#{opt_prefix}/test/test-daemon.sh"
    system "sh", "#{opt_prefix}/test/test-qos.sh"
    system "sh", "#{opt_prefix}/test/test-pause.sh"
    system "sh", "#{opt_prefix}/test/test-wake.sh"
    system "sh", "#{opt_prefix}/test/test-slotstop.sh"
  end
end
