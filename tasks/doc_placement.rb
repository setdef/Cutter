# frozen_string_literal: true

require "prism"
require_relative "doc_placement/comment_block"
require_relative "doc_placement/misplaced"

class DocPlacement
  DEFINITIONS = [Prism::DefNode, Prism::ClassNode, Prism::ModuleNode, Prism::SingletonClassNode].freeze

  def self.definition_lines(node)
    nested = node.compact_child_nodes.flat_map { |child| definition_lines(child) }
    DEFINITIONS.any? { |kind| node.is_a?(kind) } ? [node.location.start_line, *nested] : nested
  end

  def initialize(path)
    @path = path
    result = Prism.parse_file(path)
    @definition_lines = DocPlacement.definition_lines(result.value)
    @own_line_comments = result.comments.reject(&:trailing?).to_h do |comment|
      [comment.location.start_line, comment.slice]
    end
  end

  def misplaced
    @definition_lines.filter_map do |line|
      above = line - 1
      Misplaced.new(@path, above) if comment_block_ending_at(above).documentation?
    end
  end

  private

  def comment_block_ending_at(line)
    CommentBlock.new(line.downto(1).lazy.map { |number| @own_line_comments[number] }.take_while(&:itself).to_a)
  end
end
