require 'rails_helper'

RSpec.describe 'Subscriptions', type: :request do
    let(:user) do
        User.create!(
            email: 'pablo@teste.com',
            name: 'Pablo',
            password: '123456',
            phone: '33334444'
        )
    end

    let(:subscription) do
        Subscription.create!(
            name: 'Netflix',
            category: 'streaming',
            due_date: '25',
            price: 59.90,
            user: user
        )
    end

    describe 'GET / subscriptions' do
        context 'when the user is not authenticated' do
            it 'redirects to the login page' do
                get subscriptions_path

                expect(response).to redirect_to(new_user_session_path)
            end
        end

        context 'when the user is authenticated' do
            it "displays only the current user's subscriptions" do
                user_2 = User.create!(
                    email: 'adrielle@teste.com',
                    name: 'Adrielle',
                    password: '123456',
                    phone: '44443333'
                )

                Subscription.create!(name: 'netflix', category: 'streaming', due_date: '25', price: 59.90, user: user)
                Subscription.create!(name: 'Spotify_User2', category: 'streaming', due_date: '25', price: 21.90, user: user_2)

                sign_in user
                get subscriptions_path

                expect(response).to have_http_status(:ok)
                expect(response.body).to include('netflix')
                expect(response.body).not_to include('Spotify_User2')
            end
        end
     end

    describe 'POST / subscriptions' do
        context 'with valid parameters' do
            let(:valid_params) do
                {
                    subscription: { name: 'Netflix',
                    category: 'streaming',
                    due_date: '25',
                    price: 59.90 }
                }
            end
            it 'creates a new subscriptions and redirects to the index page' do
                sign_in user

                expect { post subscriptions_path, params: valid_params }.to change(user.subscriptions, :count).by(1)
                expect(response).to redirect_to(subscriptions_path)
            end
        end

        context 'with invalid parameters' do
            let(:invalid_params) do
                {
                    subscription: { name: 'Netflix',
                    category: 'streaming',
                    due_date: '25',
                    price: -20 }
                }
            end

            it 'does not create a new subscription and returns unprocessable_entity' do
                sign_in user

                expect { post subscriptions_path, params: invalid_params }.not_to change(user.subscriptions, :count)
                expect(response).to have_http_status(:unprocessable_entity)
            end
        end
    end

    describe 'PATCH / subscriptions/ :id' do
        context 'with new valid parameters' do
            let(:valid_params) do
                {
                    subscription: {
                        name: 'Netflix new',
                        price: 19.90
                    }
                }
            end

            it 'updates the subscription and redirect to the updated subscription' do
                sign_in user

                patch subscription_path(subscription), params: valid_params
                expect(subscription.reload.name).to eq('Netflix new')
                expect(subscription.reload.price).to eq(19.90)
                expect(response).to redirect_to(subscription_path)
            end
        end

        context 'when the new paremeters are invalid' do
            let(:invalid_params) do
                {
                    subscription: {
                        name: 'Netflix new',
                        price: -20
                    }
                }
            end

            it 'does not update the subscription and returns unprocessable_entity' do
                sign_in user

                patch subscription_path(subscription), params: invalid_params
                expect(subscription.reload.name).to eq('Netflix')
                expect(subscription.price).not_to eq(-20)
                expect(response).to have_http_status(:unprocessable_entity)
            end
        end
    end

    describe 'DELETE/ subscription/ :id' do
        context 'when the subscription belongs to the current user' do
            let!(:subscription) do
                user.subscriptions.create!(
                    name: 'Netflix',
                    category: 'streaming',
                    due_date: '25',
                    price: 59.90
                )
            end

            it 'delete the subscription and redirec to the index page' do
                sign_in user

                expect { delete subscription_path(subscription) }.to change(user.subscriptions, :count).by(-1)
                expect(response).to redirect_to(subscriptions_path)
            end
        end

        context 'when the subscription belongs to another user' do
            let(:other_user) do
                User.create!(
                    name: 'Other_user',
                    phone: '219999999',
                    email: 'other_user@email.com',
                    password: '123456'
                )
            end

            let!(:other_subscription) do
                other_user.subscriptions.create!(
                    name: 'Amazon Prime',
                    category: 'streaming',
                    due_date: '15',
                    price: 29.90
                )
            end

            it 'does not delete the subscription and returns not_found' do
                sign_in user

                expect { delete subscription_path(other_subscription) }.not_to change(Subscription, :count)
                expect(response).to have_http_status(:not_found)
            end
        end
    end
end
