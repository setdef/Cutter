# frozen_string_literal: true

class RecordingPublisher
  Given = Struct.new(:key, :expires_at)

  attr_reader :asked

  def initialize(expires_at: Time.utc(2999))
    @expires_at = expires_at
    @asked = []
  end

  def for(audience) = record("token for #{audience}", "id.token")

  def key(id_token) = record("key for #{id_token}", Given.new("rubygems_key", @expires_at))

  def push(key, bytes) = record("push #{bytes} with #{key}", :pushed)

  private

  def record(question, answer)
    @asked << question
    answer
  end
end
