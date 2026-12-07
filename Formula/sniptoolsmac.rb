# Stops `brew install` and `brew upgrade` while a copy from ./install.sh is in Applications, as
# ./install.sh stops while Homebrew has SnipToolsMac: two copies would share one app id.
# Homebrew's own copy there is a link, so only a real folder counts.
class NoInstallShCopyRequirement < Requirement
  fatal true

  satisfy(build_env: false) do
    app = "/Applications/SnipToolsMac.app"
    !File.directory?(app) || File.symlink?(app)
  end

  def message
    <<~EOS
      SnipToolsMac is installed with ./install.sh.
      Update it in its folder with: git pull && ./install.sh
      To use Homebrew instead, run ./uninstall.sh in that folder first.
    EOS
  end

  def display_s
    "No copy from ./install.sh"
  end
end

class Sniptoolsmac < Formula
  desc "Snipping tool for the Mac, inspired by the one on Windows"
  homepage "https://github.com/novalb12/SnipToolsMac"
  url "https://github.com/novalb12/SnipToolsMac/archive/refs/tags/v1.0.0.tar.gz"
  # The Release workflow in novalb12/SnipToolsMac sets url and sha256 for each release.
  sha256 "accd9784e586adaa8c11f100a4b7917984c346b0065575030fda8978fe32745f"
  license "MIT"
  head "https://github.com/novalb12/SnipToolsMac.git", branch: "main"

  depends_on macos: :sequoia
  depends_on NoInstallShCopyRequirement

  def install
    # Swift builds with the SDK that comes with it, as when ./install.sh runs in Terminal.
    ENV.delete "SDKROOT"
    # SwiftPM's own sandbox can't run inside Homebrew's.
    system "./build.sh", "--disable-sandbox", prefix
    bin.install "uninstall.sh" => "sniptoolsmac-uninstall"
    # Opens the app the way Finder does, so macOS asks SnipToolsMac itself (not Terminal) to record the screen.
    (bin/"sniptoolsmac").write <<~SH
      #!/bin/sh
      exec open "#{opt_prefix}/SnipToolsMac.app"
    SH
    chmod 0755, bin/"sniptoolsmac"
  end

  def caveats
    <<~EOS
      Open SnipToolsMac with:
        sniptoolsmac
      The first time, it adds itself to Applications. After that it opens at login by itself.

      macOS then asks to let it record the screen. If SnipToolsMac isn't in the list in System
      Settings, click + and choose it from Applications. macOS asks again after every upgrade.
      After `brew upgrade`, quit SnipToolsMac from its menu bar icon and run sniptoolsmac again.

      To remove it with its login item, permissions and settings, run:
        sniptoolsmac-uninstall
    EOS
  end

  test do
    app = prefix/"SnipToolsMac.app"
    assert_path_exists app/"Contents/MacOS/SnipToolsMac"
    assert_predicate bin/"sniptoolsmac", :executable?
    system "codesign", "--verify", "--strict", app
  end
end
