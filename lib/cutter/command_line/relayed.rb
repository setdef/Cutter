# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "../unpublishable"
require_relative "refusal"

module Cutter
  module CommandLine
    module Relayed
      def self.refusing
        yield
      rescue GitHub::Error, Unpublishable
        raise Refusal, $ERROR_INFO.to_s, cause: nil
      end

      def self.told
        yield
        nil
      rescue GitHub::Error, Unpublishable
        $ERROR_INFO.to_s
      end
    end
  end
end
