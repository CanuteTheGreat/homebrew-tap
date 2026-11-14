class CtgMacLlm < Formula
  desc "Ollama on a personal Mac only while it is on the home LAN (not VPN), on AC and idle"
  homepage "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap"
  url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Resources/ctg-mac-llm-1.1.0.tar.gz"
  sha256 "8542f13b274717180df91a36c0c0e548e6f24b2a02d3a6befd32beeb31159bc2"
  license "Apache-2.0"

  depends_on "ctg-mac-ci-runner" # the gate (ctg-mac-ci-gate) is reused, not copied
  depends_on "mlx-lm"
  depends_on "ollama"
  depends_on :macos

  def install
    bin.install Dir["bin/*"]
    prefix.install "test", "README.md"
    (etc/"ctg-mac-llm").mkpath
    (etc/"ctg-mac-llm/llm.conf").write(File.read("etc/llm.conf")) unless (etc/"ctg-mac-llm/llm.conf").exist?
  end

  # One launchd job (the guard). ollama's own brew service must stay stopped: the guard is the only thing that starts the server.
  service do
    run [opt_bin/"ctg-mac-llm-guard", "run"]
    keep_alive true
    run_type :immediate
    process_type :background
    nice 10
    throttle_interval 15
    environment_variables PATH: std_service_path_env
    log_path var/"log/ctg-mac-llm.log"
    error_log_path var/"log/ctg-mac-llm.log"
  end

  def caveats
    <<~EOS
      Never run `brew services start ollama`: the guard starts the server (127.0.0.1:11434) only while the gate says RUN.
      Gate: #{etc}/ctg-mac-ci/gate.conf   Guard: #{etc}/ctg-mac-llm/llm.conf   Start: brew services start ctg-mac-llm
    EOS
  end

  test do
    system "sh", "#{opt_prefix}/test/test-guard.sh"
  end
end
