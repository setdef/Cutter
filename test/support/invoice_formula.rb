# frozen_string_literal: true

require "cutter/homebrew/formula"

module InvoiceFormula
  # A formula as a person writes it, for the release 1.2.0 of acme/invoice.
  # Each hash is one letter, repeated.
  TEXT = <<~RUBY.freeze
    class Invoice < Formula
      desc "Sends invoices"
      homepage "https://github.com/acme/invoice"
      url "https://github.com/acme/invoice/releases/download/v1.2.0/invoice-arm64-darwin.tar.gz"
      sha256 "#{'a' * 64}"
      license "MIT"

      on_macos do
        depends_on arch: :arm64
      end

      on_linux do
        on_intel do
          url "https://github.com/acme/invoice/releases/download/v1.2.0/invoice-x86_64-linux.tar.gz"
          sha256 "#{'b' * 64}"
        end
      end

      resource "fonts" do
        url "https://example.com/fonts-1.2.0.tar.gz"
        sha256 "#{'c' * 64}"
      end

      def install
        # Ada's note: keep the whole folder.
        libexec.install Dir["*"]
        bin.install_symlink libexec/"invoice"
      end
    end
  RUBY
  PATH = "Formula/invoice.rb"
  FILES = %w[invoice-arm64-darwin.tar.gz invoice-x86_64-linux.tar.gz].freeze

  def self.of(text = TEXT, name: "invoice") = Cutter::Homebrew::Formula.new("Formula/#{name}.rb", text)

  def self.with(old, new) = of(TEXT.gsub(old, new))

  def self.stating(*lines) = of("class Invoice < Formula\n#{lines.map { "  #{it}\n" }.join}end\n")

  def self.address(path) = %(url "https://github.com/acme/invoice/releases/download/#{path}")
end
