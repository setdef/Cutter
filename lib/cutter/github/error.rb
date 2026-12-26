# frozen_string_literal: true

require "English"

module Cutter
  module GitHub
    class Error < StandardError
      # @dynamic status
      attr_reader :status

      def self.answered(request_line, status)
        # The body stays out of the message, since a message gets written to
        # a log that other people read.
        new("GitHub answered #{status} to #{request_line}", status:)
      end

      # What GitHub answers a token that may not use the repository's issues,
      # or a repository whose issues are turned off: 403, 404, or 410 to the
      # request that files one, and 404 to the list. A 401 is a token GitHub
      # doesn't accept.
      ACCESS = [401, 403, 404, 410].freeze

      def self.caught
        # Steep types what a rescue clause holds as an Exception?, whichever
        # class the clause names, and RuboCop and Reek disagree on a name for it.
        failure = $ERROR_INFO
        failure.is_a?(Error) ? failure : raise(TypeError, "no #{name} is being rescued")
      end

      def self.refusal(failure) = failure.repeats? ? failure.to_s : raise(failure)

      def self.access_refused?(failure) = failure.repeats? && ACCESS.include?(failure.status)

      def initialize(message = nil, status: nil)
        super(message)
        @status = status
      end

      def repeats?
        # A status of 4xx that asks for no other try says the request is
        # wrong, or refused, which it stays for a later run.
        code = @status.to_i
        code.between?(400, 499) && !Rejected::TRY_AGAIN.include?(code)
      end

      def forbidden? = repeats? && @status == 403
    end

    class Unanswered < Error; end

    class Limited < Error
      def repeats? = false
    end

    class Rejected < Error
      # GitHub answers these to ask for another try, so they say nothing of
      # the caller's setup.
      TRY_AGAIN = [408, 429].freeze

      def self.answered(request_line, status)
        status.between?(400, 499) && !TRY_AGAIN.include?(status) ? super : Error.answered(request_line, status)
      end
    end

    class AppRejected < Rejected; end

    class Denied < Rejected
      # GitHub answers these to a token that may not make the request.
      STATUSES = [401, 403].freeze

      def self.answered(request_line, status)
        STATUSES.include?(status) ? super : Error.answered(request_line, status)
      end
    end
  end
end
