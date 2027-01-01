# frozen_string_literal: true

require_relative "../cutter_commit"
require_relative "../maker_line"

module Cutter
  module GitHub
    class TaggedCommit
      def initialize(json)
        @json = json
      end

      def sha = @json.fetch("sha")

      def maker_of(tag)
        # A person may tag their 1.0.0 on a commit that Cutter released under
        # another tag, whose run has nothing of 1.0.0.
        MakerLine.id(message) if released.include?(tag)
      end

      private

      def message = @json.fetch("commit").fetch("message")

      def released = CutterCommit.new(message.lines.first.to_s.chomp).released_tags.to_a
    end
  end
end
