# frozen_string_literal: true

require "digest"
require "json"
require_relative "../unpublishable"

module Cutter
  module Recipes
    class Checked
      # What a job without the key found in each recipe that a release calls
      # for, by the recipe's digest. The job that pushes makes the recipe anew,
      # so nothing of the job that ran the recipes' code gets into it.
      UNCHECKED = "the check of %<path>s didn't run on what is there now; run the check job again, and the push " \
                  "follows it"

      def self.digest(recipe) = Digest::SHA256.hexdigest(recipe.text)

      def self.read(text)
        given = JSON.parse(text)
        faults, stopped = given.values_at("faults", "stopped") if given.is_a?(Hash)
        new(faults.is_a?(Hash) ? faults : {}, Array(stopped))
      rescue JSON::ParserError
        new({}, [])
      end

      def initialize(faults, stopped)
        @faults = faults
        @stopped = stopped
      end

      def to_s = JSON.generate({ faults: @faults, stopped: @stopped })

      def sound?(recipe)
        found = @faults.fetch(Checked.digest(recipe)) do
          raise Unpublishable, [format(UNCHECKED, path: recipe.path), *@stopped].join(": ")
        end
        Array(found).empty?
      end

      def faults_apart(recipe)
        # A recipe that is there already has no faults here: the check left them
        # out of the new one's.
        [*@faults[Checked.digest(recipe)]].map(&:to_s)
      end
    end
  end
end
