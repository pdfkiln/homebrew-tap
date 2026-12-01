class Pdfkiln < Formula
  desc "Drop-in replacement for wkhtmltopdf, powered by Chromium"
  homepage "https://pdfkiln.org"
  version "1.5.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/pdfkiln/pdfkiln/releases/download/1.5.1/pdfkiln-1.5.1-macos-arm64.tar.gz"
      sha256 "dc18818392b0ec66fa34a1e9d6cab929510cd09f9917b7a046e69f9e47b1a6a2"
    end
  end

  # Homebrew rewrites the ID of every dylib in a keg after install: those
  # of Chromium have no room for it, and would lose Google's signature.
  # Chromium goes in as a tar, unpacked by post_install, which runs after.
  def install
    system "tar", "-cf", "chromium.tar", "chromium"
    rm_r "chromium"
    libexec.install Dir["*"]
    %w[pdfkiln wkhtmltopdf wkhtmltoimage].each { |name| bin.install_symlink libexec/name }
  end

  def post_install
    tar = libexec/"chromium.tar"
    return unless tar.exist?

    rm_r libexec/"chromium" if (libexec/"chromium").exist?
    system "tar", "-xf", tar, "-C", libexec
    tar.delete
  end

  test do
    assert_match "wkhtmltopdf 0.12.6", shell_output("#{bin}/wkhtmltopdf --version")
    assert_match "wkhtmltoimage 0.12.6", shell_output("#{bin}/wkhtmltoimage --version")
  end
end
