# frozen_string_literal: true

require_relative "connection"

module Cutter
  module CommandLine
    class ChannelWork
      def initialize(name, plan)
        @name = name
        @plan = plan
        @connections = plan.tasks.map { Connection.new(it) }
      end

      def show(view) = view.plan("cutter connect #{@name} will, for #{project}", @connections.to_h(&:row), @plan.notes)

      def carry_out(view)
        return if @connections.empty?

        begin
          @plan.open
          @connections.each { view.made(it.make) }
        ensure
          # A person who stops the command, or a step that fails, leaves no
          # login behind that the command made.
          @plan.close
        end
      end

      def finish(view)
        closing = @plan.closing
        finished(view, whole? ? closing.done : closing.again)
        whole? ? 0 : 1
      end

      def leave(view)
        finished(view, ["Next, run cutter connect #{@name} without --dry-run."])
        0
      end

      private

      def project = @plan.project

      def whole? = @connections.none?(&:failed?)

      def finished(view, nexts)
        view.finish({ channel: @name, project:, packages: @connections.map(&:to_h) }, nexts)
      end
    end
  end
end
