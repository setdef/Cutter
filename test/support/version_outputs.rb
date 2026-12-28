# frozen_string_literal: true

module VersionOutputs
  # The outputs of the version workflow and of the cut workflow, each handed
  # on from `source`, such as a step.
  NAMES = %w[commit version tag versions].freeze

  def self.from(source) = NAMES.to_h { [it, "${{ #{source}.outputs.#{it} }}"] }
end
