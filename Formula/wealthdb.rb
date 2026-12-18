# Written by shared/brew/formula.sh of the wealthdb repository; edit it
# there, and write this file again.
class Wealthdb < Formula
  desc "Household finances from every bank and broker, in one local database"
  homepage "https://github.com/smartpointer-com/wealthdb"
  url "https://github.com/smartpointer-com/wealthdb/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "7edf7df5dec71b5ebd46b00903fb43e6e4725e6a78d8532e08473e9e5d183959"
  license "MIT"

  bottle do
    root_url "https://github.com/smartpointer-com/wealthdb/releases/download/v0.11.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "434fb708dad49e562373281a8accec6ba1f1547d957f4fe0e9ae2fff4e3113c1"
  end

  resource "images" do
    url "https://github.com/smartpointer-com/wealthdb/releases/download/v0.11.0/images.lock"
    sha256 "c817b8630a0fde5e33c2710966f5e66a55ce23e798b62172deda5e21c551c0e4"
  end

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos
  depends_on "openjdk@21"
  depends_on "python@3.13"

  def install
    # The build downloads the Go modules go.sum names, each held to its
    # checksum there, and nothing else: no module go.sum lacks, and no
    # other Go toolchain than the one Homebrew installed.
    ENV["GOFLAGS"] = "-mod=readonly"
    ENV["GOTOOLCHAIN"] = "local"

    system "./configure", "--engine=native", "--prefix=#{prefix}",
           "GO=#{formula_opt_bin("go")}/go",
           "PYTHON=#{formula_opt_bin("python@3.13")}/python3.13",
           "JAVA=#{formula_opt_bin("openjdk@21")}/java"
    system "make", "build-wealthdb"
    # The release's images.lock, at the root: make install copies it.
    resource("images").stage { buildpath.install "images.lock" }
    system "make", "install"
  end

  def caveats
    <<~EOS
      To set up wealthdb, run:
        wealthdb config
      It asks a few questions, then collects the data of your banks.
      From then on, one command does the rest and fetches what is new:
        wealthdb refresh

      Most collectors that sign in to a bank run in a container. The
      first one asks before it installs what that needs:
        brew install colima docker
    EOS
  end

  test do
    assert_match "wealthdb", shell_output("#{bin}/wealthdb version")
    # No config yet: validate says so, and names the setup.
    assert_match "wealthdb config", shell_output("#{bin}/wealthdb config validate 2>&1", 2)
  end
end
