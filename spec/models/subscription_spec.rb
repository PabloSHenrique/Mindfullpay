require 'rails_helper'

RSpec.describe Subscription, type: :model do
    let(:user) do
        User.create!(
        email: 'pablo@teste.com',
        password: '123456',
        name: 'Pablo',
        phone: '33334444'
        )
    end

    let(:subscription) do
         subscription = Subscription.new(
            name: 'netflix',
            due_date: '25',
            category: 'streaming',
            price: 59.90,
            user: user
        )
    end
    describe 'validations' do
        it 'is valid with a user and all required attributes' do
            expect(subscription).to be_valid
        end

        it 'is invalid without a name' do
            subscription.name = nil

            expect(subscription).not_to be_valid
            expect(subscription.errors[:name]).to be_present
        end

        it 'is invalid without a price' do
            subscription.price = nil

            expect(subscription).not_to be_valid
            expect(subscription.errors[:price]).to be_present
        end

        it 'is invalid when the price is less than or equal to zero' do
            subscription.price = -20

            expect(subscription).not_to be_valid
            expect(subscription.errors[:price]).to be_present
        end

        it 'is invalid without a category' do
            subscription.category = nil

            expect(subscription).not_to be_valid
            expect(subscription.errors[:category]).to be_present
        end

        it 'is invalid without a due date' do
            subscription.due_date = nil

            expect(subscription).not_to be_valid
            expect(subscription.errors[:due_date]).to be_present
        end
    end
end
