require 'spec_helper'

describe Appboy::API do
  let(:http) { double(:http) }

  subject(:api) { described_class.new(:app_group_id) }

  before { allow(Appboy::HTTP).to receive(:new).and_return(http) }

  def expect_post(path, body)
    expect(http).to receive(:post).with(path, { app_group_id: :app_group_id }.merge(body))
  end

  it 'tracks users' do
    expect_post '/users/track', attributes: [{ external_id: 1 }], events: [], purchases: []

    api.track_users(attributes: [{ external_id: 1 }])
  end

  it 'deletes users' do
    expect_post '/users/delete', external_ids: [1], appboy_ids: []

    api.delete_users(external_ids: [1])
  end

  it 'triggers campaigns' do
    expect_post '/campaigns/trigger/send',
      campaign_id: 1, trigger_properties: { foo: 'bar' }, recipients: [{ external_user_id: 1 }]

    api.trigger_campaigns(
      campaign_id: 1, trigger_properties: { foo: 'bar' }, recipients: [{ external_user_id: 1 }]
    )
  end

  it 'sends messages' do
    expect_post '/messages/send', messages: [:message], external_user_ids: [1], segment_ids: []

    api.send_messages(messages: [:message], external_user_ids: [1])
  end

  it 'schedules messages' do
    expect_post '/messages/schedule',
      segment_ids: [2], send_at: :tomorrow, deliver_in_local_timezone: false, messages: [:message]

    api.schedule_messages(send_at: :tomorrow, messages: [:message], segment_id: 2)
  end

  it 'updates email status' do
    expect_post '/email/status', email: 'a@example.com', subscription_state: 'opted_in'

    api.email_status(email: 'a@example.com', status: 'opted_in')
  end

  it 'exports users' do
    expect_post '/users/export/ids', external_ids: [1]

    api.export_users(external_ids: [1])
  end
end
