# frozen_string_literal: true

module Cutter
  module Npm
    class Delivery
      # How often, and how long apart in seconds, Cutter asks npm for a package
      # it has just published, before it publishes one that needs it.
      LOOKS = 60
      PAUSE = 5

      def initialize(registry, program, step, pause: ->(seconds) { sleep(seconds) })
        @registry = registry
        @program = program
        @step = step
        @pause = pause
      end

      def publish(package, version)
        problem = @program.publish(package, package.dist_tag(version, @registry))
        # npm may have taken a package whose answer never came.
        return problem if problem && !package.found(@registry).holds?(package)

        @step.summarize("Published #{package} to npm.")
        nil
      end

      def await(package)
        return if LOOKS.times.any? { |look| arrived?(package, look) }

        "npm took #{package}, and doesn't serve it yet"
      end

      def pass(packages)
        packages.each { @step.notice("npm has #{it} already, so Cutter published nothing of it") }
      end

      private

      def arrived?(package, look)
        @pause.call(PAUSE) if look.positive?
        package.found(@registry).there?
      end
    end
  end
end
