# frozen_string_literal: true

module Cutter
  module WinGet
    class Review
      # A check that failed for a reason which may pass, or which goes away
      # once Cutter writes the request anew.
      PASSING = /\A(?:Internal-Error|URL-Validation-Error|
                 Error-(?:Analysis-Timeout|Installer-Availability|Hash-Mismatch)|
                 Validation-(?:Hash-Verification-Failed|Open-Url-Failed|Merge-Conflict))/x
      # What no change to the request settles.
      HELD = /\A(?:Needs-CLA|Binary-Validation-Error|Validation-Defender-Error|Policy-Test-|Changes-Requested)/
      # What Microsoft's bot adds to another label, or a reviewer to a comment.
      ASKED = /\A(?:Needs-Author-Feedback|Blocking-Issue)\z/

      HINTS = {
        /\ANeeds-CLA/ => "a person has to agree to Microsoft's Contributor License Agreement, once for the account: " \
                         "sign in to GitHub as it, and answer the comment there that asks for it",
        /\A(?:Binary|Validation-Defender)/ => "a virus scan found something in the app. When that is wrong, send " \
                                              "the file to https://www.microsoft.com/wdsi/filesubmission, and " \
                                              "answer there as the account",
        /\APolicy-Test-/ => "Microsoft's policies may not allow something about the app"
      }.freeze
      READ = "read what the reviewer or Microsoft's bot wrote there, and answer as the account"

      def self.hint(label) = HINTS.find { |form, _| form.match?(label) }&.last || READ

      def initialize(labels)
        @labels = labels
      end

      def passing = held.empty? ? @labels.grep(PASSING) : []

      def asks
        # The bot asks the author to act on each failure, which Cutter does.
        asked = passing.any? ? held : @labels.grep(Regexp.union(HELD, ASKED))
        asked.to_h { [it, Review.hint(it)] }
      end

      private

      def held = @labels.grep(HELD)
    end
  end
end
