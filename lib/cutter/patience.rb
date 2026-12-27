# frozen_string_literal: true

module Cutter
  class Patience
    def initialize(looks, pause, wait: ->(seconds) { sleep(seconds) })
      @looks = looks
      @pause = pause
      @wait = wait
    end

    def seek
      @looks.times do |look|
        @wait.call(@pause) if look.positive?
        found = yield
        return found if found
      end
      nil
    end
  end
end
