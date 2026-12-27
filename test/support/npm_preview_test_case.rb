# frozen_string_literal: true

require "cutter/npm/preview"
require "support/npm_test_case"

class NpmPreviewTestCase < NpmTestCase
  private

  def preview
    summarized { |artifact, step| Cutter::Npm::Preview.new(npm, step).show(artifact) }.last.lines(chomp: true)
  end
end
