# frozen_string_literal: true

require_relative "tag_form"

module Cutter
  class BranchName
    # A name that `git check-ref-format --branch` takes: no part starts with
    # a period or ends with .lock, and none is empty.
    FORM = %r{\A(?![-/]|HEAD\z)(?!.*(?:/\.|\.\.|//|@\{|\.lock(?:/|\z)|[./]\z))(?!\.)[^\x00-\x20\x7f~^:?*\[\\]+\z}

    # The names Cutter needs for something else, with why. git keeps no
    # branch under another branch's name, so a branch called `release` would
    # keep every release line from being cut.
    TAKEN = {
      %r{\Abisect(?:/|\z)} => "is a name that the build cop needs for the bisect/ branches it tries commits on",
      %r{\Arelease\z|release/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)(?:/|\z)} =>
        "is a name that Cutter needs for the branches of release lines, such as release/1.0",
      %r{(?:\A|/)v?#{TagForm::NUMBERS}(?:-[\w.-]+)?\z} =>
        "is a name that a version's tag may have, such as v1.0.0, and GitHub could take one for the other"
    }.freeze

    def initialize(text)
      @text = text
    end

    def problem = FORM.match?(@text) ? taken : "is not a name that git takes for a branch"

    def under?(other) = @text.start_with?("#{other}/")

    private

    def taken = TAKEN.find { |form, _| form.match?(@text) }&.last
  end
end
