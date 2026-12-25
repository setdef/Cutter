# frozen_string_literal: true

# A release the fake of GitHub published: its tag, its page, and its files'
# contents by name.
PublishedRelease = Data.define(:tag, :page, :assets) do
  def title = page.title

  def notes = page.notes

  def prerelease? = page.prerelease?

  def latest? = page.latest?
end
