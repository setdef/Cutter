# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class Connection
      def initialize(task)
        @task = task
        @problem = nil
        @state = :waiting
      end

      def row = [@task.package, @task.todo]

      def make
        @problem = @task.run
        @state = @problem ? :failed : :done
        self
      end

      def failed? = @state == :failed

      def line = Printable.text("#{@task.package}: #{@problem || @task.done}")

      def to_h = { package: @task.package, todo: @task.todo, done: @state == :done, problem: @problem }
    end
  end
end
