# frozen_string_literal: true

require "psych"

module Cutter
  class BoundedAliases
    # GitHub runs a workflow that has aliases. Psych hands out one object for
    # a node and its aliases, so loading it is cheap, but whatever walks the
    # value afterward walks each copy, and an alias of a node that holds it
    # never ends. So this is the most that aliases may add, counted in the bytes of each scalar plus
    # one for each node, about what writing them out would add to the file.
    LIMIT = 512 * 1024

    def self.allowed? = true

    def self.problem(text)
      root = Psych.parse_stream(text).children.first&.root
      new.problem(root) if root
    end

    def initialize
      @sizes = {}
      @added = 0
    end

    def problem(root)
      size(root)
      return "one of its aliases refers to a node that holds it" if @added.infinite?

      "its aliases would add more than 512 KiB to it, the most Cutter reads" if @added > LIMIT
    end

    private

    def size(node)
      return copied(node.anchor) if node.alias?

      node.scalar? ? scalar(node) : collection(node)
    end

    def copied(anchor)
      # An anchor that Psych doesn't know counts for nothing, since Psych then
      # refuses the file.
      @sizes.fetch(anchor, 0).tap { @added += it }
    end

    def scalar(node) = anchored(node) { node.value.bytesize + 1 }

    def collection(node) = anchored(node) { node.children.sum(1) { size(it) } }

    def anchored(node)
      anchor = node.anchor
      # Endless while the node is being counted, which is when an alias of it
      # is inside it.
      @sizes[anchor] = Float::INFINITY
      # Capped, since each level of aliases multiplies the sizes.
      @sizes[anchor] = [yield, LIMIT + 1].min
    end
  end
end
