# frozen_string_literal: true

module Cutter
  module Npm
    class Delivery
      def initialize(registry, program, step, lookout)
        @registry = registry
        @program = program
        @step = step
        @lookout = lookout
      end

      def publish(package, version)
        problem = @program.publish(package, package.dist_tag(version, @registry))
        # npm may have taken a package whose answer never came.
        return problem if problem && !package.found(@registry).holds?(package)

        @step.summarize("Published #{package} to npm.")
        nil
      end

      def await(packages) = @lookout.await(packages)

      def pass(packages)
        packages.each { @step.notice("npm has #{it} already, so Cutter published nothing of it") }
      end
    end
  end
end
