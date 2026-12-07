# Written by shared/brew/formula.sh of the wealthdb repository; edit it
# there, and write this file again.
class Wealthdb < Formula
  desc "Household finances from every bank and broker, in one local database"
  homepage "https://github.com/smartpointer-com/wealthdb"
  url "https://github.com/smartpointer-com/wealthdb/archive/refs/tags/v0.10.5.tar.gz"
  sha256 "c7217cfcec27fae4fac835659a5feea4c4ed3b8fef234a8457b5b9bd34e3558c"
  license "MIT"

  bottle do
    root_url "https://github.com/smartpointer-com/wealthdb/releases/download/v0.10.5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "d0b8bdddf3ffffc870b5d735049998a26ee455f75b33fbf5cbbcd9d3f77a8191"
  end

  resource "images" do
    url "https://github.com/smartpointer-com/wealthdb/releases/download/v0.10.5/images.lock"
    sha256 "65ef45ec2e9f55c884c33d697d669728ef6a0e335d03bc68f2bed4bff6e0922c"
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
      It asks a few questions, and names the next command at each step.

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
