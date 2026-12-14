require 'rails_helper'
require 'json'

RSpec.describe "Events", type: :request do
  describe 'create' do

    before(:all) do
      @my_user = create(:user)

      headers = { 'ACCEPT' => 'application/json' }
      post "/sign_in", params: { email: @my_user.email, password: @my_user.password }, headers: headers

      auth_token = JSON.parse(response.body)["auth_token"]
      @headers = { 'ACCEPT' => 'application/json', 'Authorization' => "Token #{auth_token}" }
    end

    it 'creates an event' do

      post "/events", params: { title: 'k flay', description: "come see this fun show with me", start_date_time: DateTime.now + 5.days }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      expect(res['title']).to eq('k flay')
      expect(res['start_date_time']).to_not be_nil
      expect(res['end_date_time']).to_not be_nil
    end

    it 'creates a feed item if public' do

      post "/events", params: { title: 'k flay', description: "come see this fun show with me", start_date_time: DateTime.now + 5.days }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      expect(res['title']).to eq('k flay')
      expect(res['start_date_time']).to_not be_nil
      expect(res['end_date_time']).to_not be_nil
      expect(res['id']).to be_present

      event = Event.find_by(id: res['id'])
      expect(event.feed_item).to be_present
    end

    it 'creates an event with end time' do
      post "/events", params: { title: 'k flay', description: "come see this fun show with me", start_date_time: DateTime.now + 5.days, end_date_time: DateTime.now + 10.days }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      expect(res['title']).to eq('k flay')
    end

    it 'requires a title' do

      post "/events", params: { description: "come see this fun show with me", start_date_time: DateTime.now + 5.days }, headers: @headers

      expect(response).to have_http_status(:unprocessable_content)
      res = JSON.parse(response.body)
      expect(res['error']).to eq("title: can't be blank")
    end

    it 'requires a time' do

      post "/events", params: { title: 'k flay', description: "come see this fun show with me" }, headers: @headers

      expect(response).to have_http_status(:unprocessable_content)
      res = JSON.parse(response.body)
      expect(res['error']).to eq("start_date_time: can't be blank")
    end

    it 'creates an event and sends your friends a notification' do
      friend = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend)

      post "/events", params: {
        title: 'k flay',
        description: "come see this fun show with me",
        start_date_time: DateTime.now + 5.days,
      }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      expect(res['title']).to eq('k flay')
      expect(res['start_date_time']).to_not be_nil
      expect(res['end_date_time']).to_not be_nil

      expect(friend.notifications.size).to eq(1)
      expect(friend.notifications.first.message).to eq("#{@my_user.name} created a new event")
    end

    it 'creates a private event and invites your friends' do
      friend = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend)
      post "/events", params: {
        title: 'k flay',
        description: "come see this fun show with me",
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        invited_friend_ids: [friend.id]
      }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      expect(res['title']).to eq('k flay')
      expect(Event.find_by(id: res['id']).rsvps.size).to eq(1)
      expect(friend.rsvps.size).to eq(1)
      expect(friend.notifications.first.message).to eq("#{@my_user.name} invited you to an event")
    end
  end

  describe 'index' do
    let(:other_user) { create(:user) }

    before(:all) do
      @my_user = create(:user)

      headers = { 'ACCEPT' => 'application/json' }
      post "/sign_in", params: { email: @my_user.email, password: @my_user.password }, headers: headers

      auth_token = JSON.parse(response.body)["auth_token"]
      @headers = { 'ACCEPT' => 'application/json', 'Authorization' => "Token #{auth_token}" }

      @friend = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, @friend)
    end

    it 'retrieves a list of events' do
      create(:event, user: @my_user)
      create(:event, user: @friend)
      create(:event, user: @friend)

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(3)
      expect(res.first['title']).to_not be_nil

    end

    # rolling back friendship
    skip 'wont show me events by non-friend users' do
      create(:event, user: @my_user)
      create(:event, user: other_user)
      create(:event, user: other_user)

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(1)
      expect(res.first['title']).to_not be_nil

    end

    it 'will show me events by non-friend users' do
      create(:event, user: @my_user)
      create(:event, user: other_user)
      create(:event, user: other_user)

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(3)
      expect(res.first['title']).to_not be_nil

    end

    it 'retrieves a list of events, with creator_name and id' do
      create(:event, user: @friend)
      create(:event, user: @friend)
      create(:event, user: @friend)

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(3)
      expect(res.first['user']['name']).to eq(@friend.name)
      expect(res.first['user']['id']).to eq(@friend.id)
    end

    it 'retrieves a list of events, with rsvps' do
      event1 = create(:event, user: @friend)
      event2 = create(:event, user: @friend)
      create(:rsvp, event: event1, user: @my_user, status: 'going')
      create(:rsvp, event: event1, user: @friend)
      create(:rsvp, event: event2, user: @my_user)
      create(:rsvp, event: event2, user: @friend, status: 'hide')

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(2)
      # non deterministic
      expect(res[0]['rsvps'].size).to eq(2)

      expect(res.first['rsvps'].size).to eq(2)
      expect(res.first['user']['name']).to_not be_nil
      expect(res.first['user']['id']).to_not be_nil
    end

    it 'doesnt show private events' do
      event1 = create(:event, user: @friend)
      event1.apply_privacy!(visibility: "specific")

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(0)
    end

    it 'I can see a private event if im in the audience' do
      event1 = create(:event, user: @friend)
      event1.apply_privacy!(visibility: "specific", user_ids: [@my_user.id])

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(1)
    end

    it 'I can see a friends only event from my friend' do
      event1 = create(:event, user: @friend)
      event1.apply_privacy!(visibility: "friends")
      event2 = create(:event, user: other_user)
      event2.apply_privacy!(visibility: "friends")

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.map { |e| e['id'] }).to eq([event1.id])
    end

    it 'I can see a private event if its mine' do
      event1 = create(:event, user: @my_user)
      event1.apply_privacy!(visibility: "specific")

      get '/events', headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res.size).to eq(1)
      expect(res.first['visibility']).to eq('specific')
    end

  end

  describe 'show' do

    before(:all) do
      @my_user = create(:user)

      headers = { 'ACCEPT' => 'application/json' }
      post "/sign_in", params: { email: @my_user.email, password: @my_user.password }, headers: headers

      auth_token = JSON.parse(response.body)["auth_token"]
      @headers = { 'ACCEPT' => 'application/json', 'Authorization' => "Token #{auth_token}" }

      @friend = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, @friend)
    end

    it 'gets a specific event' do
      event = create(:event, user: @my_user)

      get "/events/#{event.id}", headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)

      expect(res['start_date_string']).to match(/\d?\d\/\d?\d\/\d\d\d\d/)
      expect(res['start_time_string']).to match(/\d?\d:\d\d/)
    end

    it 'gets an event with rsvps' do
      event = create(:event, user: @friend)
      create(:rsvp, user: @my_user, event: event)

      get "/events/#{event.id}", headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)

      expect(res['start_date_string']).to match(/\d?\d\/\d?\d\/\d\d\d\d/)
      expect(res['start_time_string']).to match(/\d?\d:\d\d/)
      expect(res['rsvps'].first['status']).to eq('interested')
    end

    it 'shows a private event to anyone with the link' do
      event = create(:event, user: @friend)
      event.apply_privacy!(visibility: "specific")

      get "/events/#{event.id}", headers: @headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['id']).to eq(event.id)
      expect(JSON.parse(response.body)).not_to have_key('audience')
    end

    it 'returns not found for a missing event' do
      get "/events/does-not-exist", headers: @headers

      expect(response).to have_http_status(:not_found)
    end

    it 'lists a private event to a user who rsvpd to it' do
      stranger = create(:user)
      event = create(:event, user: stranger, start_date_time: DateTime.now + 2.days)
      event.apply_privacy!(visibility: "specific")
      expect(Event.visible_to(@my_user)).not_to include(event)

      create(:rsvp, user: @my_user, event: event, status: :going)

      expect(Event.visible_to(@my_user)).to include(event)
      expect(event.reload.visible_to?(@my_user)).to be true
      get "/events", headers: @headers
      expect(JSON.parse(response.body).map { |e| e['id'] }).to include(event.id)
    end

    it 'has comments' do
      event = create(:event, user: @friend)
      create(:comment, :for_event, commentable: event, user: @my_user)
      create(:comment, :for_event, commentable: event, user: @friend)

      get "/events/#{event.id}", headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)

      expect(res['comments'].size).to eq(2)
      expect(res['comments'].first['body']).to_not be_nil
    end

  end

  describe 'update' do
    let(:other_user) { create(:user) }

    before(:all) do
      @my_user = create(:user)

      headers = { 'ACCEPT' => 'application/json' }
      post "/sign_in", params: { email: @my_user.email, password: @my_user.password }, headers: headers

      auth_token = JSON.parse(response.body)["auth_token"]
      @headers = { 'ACCEPT' => 'application/json', 'Authorization' => "Token #{auth_token}" }
    end

    it 'updates my event' do
      event = create(:event, user: @my_user)

      patch "/events/#{event.id}", params: { title: "new title" }, headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      expect(res['title']).to eq("new title")
    end

    it 'fails if editing someone elses event' do
      event = create(:event)

      patch "/events/#{event.id}", params: { title: "new title" }, headers: @headers

      expect(response).to have_http_status(:not_found)
      res = JSON.parse(response.body)
      expect(res['error']).to eq("event not found")
    end

    it 'removes notifications when a user is removed from the private event' do
      friend1 = create(:user)
      friend2 = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend1)
      Friendship.create_bidirectional_friendship!(@my_user, friend2)
      post "/events", params: {
        title: 'k flay',
        description: "come see this fun show with me",
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        invited_friend_ids: [friend1.id, friend2.id]
      }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      event = Event.find_by(id: res['id'])
      expect(friend2.notifications.size).to eq(1)

      patch "/events/#{event.id}", params: { title: "new title", invited_friend_ids: [friend1.id] }, headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      event = Event.find_by(id: res['id'])
      expect(event.rsvps.size).to eq(1)
      expect(friend2.notifications.size).to eq(0)

    end

    it 'adds notifications when a user is added to the private event' do
      friend1 = create(:user)
      friend2 = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend1)
      Friendship.create_bidirectional_friendship!(@my_user, friend2)
      post "/events", params: {
        title: 'k flay',
        description: "come see this fun show with me",
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        invited_friend_ids: [friend1.id]
      }, headers: @headers

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)
      event = Event.find_by(id: res['id'])
      expect(friend2.notifications.size).to eq(0)

      patch "/events/#{event.id}", params: { title: "new title", invited_friend_ids: [friend1.id, friend2.id] }, headers: @headers

      expect(response).to have_http_status(:ok)
      res = JSON.parse(response.body)
      event = Event.find_by(id: res['id'])
      friend2 = User.find(friend2.id)
      expect(event.rsvps.size).to eq(2)
      expect(friend2.notifications.size).to eq(1)
      expect(event.visible_to?(friend2)).to be true
    end

    it 'creates a private event with a feed item only invitees can see' do
      friend1 = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend1)
      post "/events", params: {
        title: 'k flay',
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        invited_friend_ids: [friend1.id]
      }, headers: @headers

      expect(response).to have_http_status(:created)
      event = Event.find(JSON.parse(response.body)['id'])
      expect(event.feed_item).to be_present
      expect(event.visible_to?(friend1)).to be true
      expect(event.visible_to?(other_user)).to be false
    end

    it 'updates a private event that has rsvps from non-friends' do
      friend1 = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, friend1)
      post "/events", params: {
        title: 'k flay',
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        invited_friend_ids: [friend1.id]
      }, headers: @headers
      event = Event.find(JSON.parse(response.body)['id'])
      Rsvp.create!(user: other_user, event: event, status: :going)
      Rsvp.create!(user: @my_user, event: event, status: :going)

      patch "/events/#{event.id}", params: {
        title: "new title",
        privacy: "specific",
        invited_friend_ids: [friend1.id, other_user.id, @my_user.id]
      }, headers: @headers

      expect(response).to have_http_status(:ok)
      event.reload
      expect(event.rsvps.size).to eq(3)
      expect(event.visible_to?(friend1)).to be true
      expect(event.visible_to?(other_user)).to be true
    end

    it 'drops unfriended users from the audience instead of failing' do
      friend1 = create(:user)
      friend2 = create(:user)
      ex_friend = create(:user)
      [friend1, friend2, ex_friend].each { |f| Friendship.create_bidirectional_friendship!(@my_user, f) }
      post "/events", params: {
        title: 'k flay',
        start_date_time: DateTime.now + 5.days,
        privacy: "specific",
        privacy_user_ids: [ex_friend.id],
        invited_friend_ids: [friend1.id]
      }, headers: @headers
      event = Event.find(JSON.parse(response.body)['id'])
      Friendship.where(user: [@my_user, ex_friend], friend: [@my_user, ex_friend]).destroy_all

      # privacy unchanged, new invitee merged into the existing audience
      patch "/events/#{event.id}", params: { invited_friend_ids: [friend1.id, friend2.id] }, headers: @headers
      expect(response).to have_http_status(:ok)

      # privacy resent by the form with the ex-friend still in it
      patch "/events/#{event.id}", params: {
        privacy: "specific",
        privacy_user_ids: [ex_friend.id],
        invited_friend_ids: [friend1.id, friend2.id]
      }, headers: @headers
      expect(response).to have_http_status(:ok)

      audience_ids = event.feed_item.feed_item_audiences.pluck(:user_id)
      expect(audience_ids).to contain_exactly(friend1.id, friend2.id)
    end

    it 'switches an event to public' do
      event = create(:event, user: @my_user)
      event.apply_privacy!(visibility: "specific")

      patch "/events/#{event.id}", params: { privacy: "public" }, headers: @headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['visibility']).to eq('public')
      expect(Event.public_events).to include(event)
    end

  end

  describe 'destroy' do

    before(:all) do
      @my_user = create(:user)

      headers = { 'ACCEPT' => 'application/json' }
      post "/sign_in", params: { email: @my_user.email, password: @my_user.password }, headers: headers

      auth_token = JSON.parse(response.body)["auth_token"]
      @headers = { 'ACCEPT' => 'application/json', 'Authorization' => "Token #{auth_token}" }

      @friend = create(:user)
      Friendship.create_bidirectional_friendship!(@my_user, @friend)
    end

    it 'deletes my event' do
      event = create(:event, user: @my_user)

      delete "/events/#{event.id}", params: {}, headers: @headers

      expect(response).to have_http_status(:no_content)
      deleted_event = Event.find_by(id: event.id)
      expect(deleted_event).to be_nil
    end

    it 'cannot delete someone elses event' do
      event = create(:event, user: @friend)

      delete "/events/#{event.id}", params: {}, headers: @headers

      expect(response).to have_http_status(:not_found)
      deleted_event = Event.find_by(id: event.id)
      expect(deleted_event).to_not be_nil
    end

  end
end