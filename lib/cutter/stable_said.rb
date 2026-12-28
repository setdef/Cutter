# frozen_string_literal: true

require_relative "settings_file"

module Cutter
  class StableSaid
    def initialize(stable, from)
      @stable = stable
      @from = from
    end

    def there = "#{name} points at #{@stable}, already."

    def moved(how) = "#{@from ? "Moved #{name} from #{short} to" : "Created #{name} at"} #{@stable}#{how}."

    def stays
      "#{@from ? "#{name} stays at #{short}" : "Cutter created no #{name}"}: GitHub refused the run's token a branch " \
        "at #{@stable}, whose workflow files differ from those on the default branch; give the release workflow a " \
        "GitHub App with the app-id input and the app-private-key secret, or move #{name} yourself"
    end

    private

    def name = @stable.name

    def short = @from.to_s[0, 7]
  end
end
