# frozen_string_literal: true

require "cutter/issues/open_issue"

class FakeTracker
  # The issues of one repository as Cutter asks them, in memory, record each
  # change: an issue filed, an edit of one's body, and an issue closed.
  Filed = Data.define(:title, :body)
  Edited = Data.define(:number, :body)
  Closed = Data.define(:number, :body)

  attr_reader :changes, :lists

  def initialize(open = [], failing: {})
    # Cutter's open issues, and an error that each request named in
    # `failing` raises, such as `{ open_issues: error }`.
    @open = open
    @failing = failing
    @changes = []
    @lists = 0
  end

  def self.issue(number, body) = Cutter::Issues::OpenIssue.new(number:, url: url(number), body:)

  def self.url(number) = "https://github.com/acme/invoice/issues/#{number}"

  def open_issues
    @lists += 1
    fail_for(:open_issues)
    @open
  end

  def file(title, body)
    fail_for(:file)
    @changes << Filed.new(title, body)
    FakeTracker.url(@open.size + @changes.size)
  end

  def edit(number, body)
    fail_for(:edit)
    @changes << Edited.new(number, body)
  end

  def close(number, body)
    fail_for(:close)
    @changes << Closed.new(number, body)
  end

  private

  def fail_for(request) = @failing[request]&.then { raise it }
end
