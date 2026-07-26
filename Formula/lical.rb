class Lical < Formula
  desc "Calendar assistant that finds a free slot around your meetings and rest time"
  homepage "https://github.com/tonyli508/LiCal"
  url "https://github.com/tonyli508/LiCal/archive/refs/tags/v1.2.0.tar.gz"
  # Fill in after tagging:
  #   curl -sL https://github.com/tonyli508/LiCal/archive/refs/tags/v1.2.0.tar.gz | shasum -a 256
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "Apache-2.0"
  head "https://github.com/tonyli508/LiCal.git", branch: "main"

  depends_on :macos
  depends_on xcode: ["15.0", :build]

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/lical"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lical --version")
    # Reading the calendar needs the user to grant access, so only the parser is exercised here.
    assert_match "Find a time slot", shell_output("#{bin}/lical slot --help")
  end
end
