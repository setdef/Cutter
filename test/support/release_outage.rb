# frozen_string_literal: true

module ReleaseOutage
  private

  def outage(status)
    error = Cutter::GitHub::Error.answered("POST /repos/acme/invoice/releases", status)
    github.define_singleton_method(:publish_release) { |**| raise error }
  end
end
