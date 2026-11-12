class CtgB2Mounts < Formula
  desc "Auto-mount Backblaze B2 buckets under ~/B2 with geesefs (FUSE-T)"
  homepage "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap"
  url "https://git.canutethegreat.com/CanuteTheGreat/homebrew-tap/raw/branch/main/Resources/ctg-b2-mounts-1.0.0.tar.gz"
  sha256 "70951997f30cf8ff0b537945c800cd40661cbc7fa4eb10366680fe79c18f218a"
  license "Apache-2.0"

  depends_on "canutethegreat/tap/geesefs"
  depends_on :macos

  def install
    libexec.install "ctg-b2-mounts"
    (etc/"ctg-b2-mounts.conf").write(File.read("ctg-b2-mounts.conf")) unless (etc/"ctg-b2-mounts.conf").exist?
    bin.write_exec_script libexec/"ctg-b2-mounts"
  end

  # One service: the wrapper mounts every bucket in the conf, each in its own
  # retry loop. Credentials are NOT part of this formula
  # (/usr/local/etc/geesefs-b2.credentials, root:wheel 600, read via sudo -n).
  service do
    run [opt_libexec/"ctg-b2-mounts", "run"]
    keep_alive true
    run_type :immediate
    process_type :background
    throttle_interval 15
    environment_variables PATH: std_service_path_env
    log_path var/"log/ctg-b2-mounts.log"
    error_log_path var/"log/ctg-b2-mounts.log"
  end

  def caveats
    <<~EOS
      Buckets and options: #{etc}/ctg-b2-mounts.conf
      Credentials (not managed here): /usr/local/etc/geesefs-b2.credentials
        INI-style sections [<bucket>] with aws_access_key_id / aws_secret_access_key,
        root:wheel 600; the service reads it with `sudo -n cat`.
      Start at login: brew services start ctg-b2-mounts
      Mounts appear at ~/B2/<bucket>.
    EOS
  end

  test do
    (testpath/"t.conf").write <<~CONF
      ENDPOINT="https://example.invalid"
      BUCKETS="alpha beta"
      MOUNT_ROOT="#{testpath}/mnt"
      GEESEFS_OPTS="--stat-cache-ttl 1m"
    CONF
    out = shell_output("CTG_B2_CONF=#{testpath}/t.conf #{bin}/ctg-b2-mounts dry-run")
    assert_match "alpha #{testpath}/mnt/alpha", out
    assert_match "beta #{testpath}/mnt/beta", out
    assert_match "--stat-cache-ttl 1m", out
    assert_match "--endpoint https://example.invalid", out
    assert_path_exists Formula["canutethegreat/tap/geesefs"].opt_bin/"geesefs"
  end
end
