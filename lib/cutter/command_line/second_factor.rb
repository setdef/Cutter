# frozen_string_literal: true

module Cutter
  module CommandLine
    class SecondFactor
      QUESTION = "Code from your authenticator app, or Enter to use a security key: "

      def initialize(prompt, security_key)
        @prompt = prompt
        @security_key = security_key
      end

      def code
        typed = @prompt.line(QUESTION).strip
        typed.empty? ? @security_key.code : typed
      end
    end
  end
end
