# frozen_string_literal: true

require "prism"

class DocPlacement
  class Misplaced
    # @dynamic path, line
    attr_reader :path, :line

    def initialize(path, line)
      @path = path
      @line = line
    end

    def to_s
      "#{path}:#{line}: RDoc would read this comment as the documentation of the definition below it. " \
        "Write doc comments in the .rbs declarations in sig/."
    end
  end

  DEFINITIONS = [Prism::DefNode, Prism::ClassNode, Prism::ModuleNode, Prism::SingletonClassNode].freeze

  # The tags CONTRIBUTING.md has ported code carry between snippet comments.
  SPDX_SNIPPET_TAG = /\A#\s*SPDX-(?:SnippetBegin|SnippetEnd|License-Identifier|SnippetCopyrightText|SnippetComment)\b/

  def initialize(path)
    @path = path
    @result = Prism.parse_file(path)
  end

  def misplaced
    definition_lines(@result.value).filter_map do |line|
      above = line - 1
      Misplaced.new(@path, above) if documentation?(comment_block_ending_at(above))
    end
  end

  private

  def definition_lines(node)
    nested = node.compact_child_nodes.flat_map { |child| definition_lines(child) }
    DEFINITIONS.any? { |kind| node.is_a?(kind) } ? [node.location.start_line, *nested] : nested
  end

  def comment_block_ending_at(line)
    line.downto(1).lazy.map { |number| own_line_comments[number] }.take_while(&:itself).to_a
  end

  def documentation?(comments)
    comments.any? && !comments.all?(SPDX_SNIPPET_TAG)
  end

  def own_line_comments
    @own_line_comments ||= @result.comments.reject(&:trailing?).to_h do |comment|
      [comment.location.start_line, comment.slice]
    end
  end
end
