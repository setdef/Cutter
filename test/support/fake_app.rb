# frozen_string_literal: true

# The credentials of the GitHub App a caller named, as the build cop's command
# has them, with what is wrong with the App, or nil.
FakeApp = Data.define(:problem)
