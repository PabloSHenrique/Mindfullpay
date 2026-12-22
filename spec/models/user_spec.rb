require 'rails_helper'

RSpec.describe User, type: :model do
    let(:user) do
        user = User.new(
            email: 'pablo@teste.com',
            password: '123456',
            name: 'Pablo',
            phone: '33334444'
        )
    end

    describe 'validations' do
        it 'is valid with email, password, name, and phone' do
            expect(user).to be_valid
        end

        it 'is invalid without a name' do
            user.name = nil

            expect(user).not_to be_valid
            expect(user.errors[:name]).to be_present
        end

        it 'is invalid whitout a phone' do
            user.phone = nil

            expect(user).not_to be_valid
            expect(user.errors[:phone]).to be_present
        end

        it 'is invalid with a duplicate phone' do
            user.save!

            second_user = User.new(
                name: 'Pablo',
                email: 'pablo@teste.com',
                phone: '33334444',
                password: '123456'
            )

            expect(second_user).not_to be_valid
            expect(second_user.errors[:phone]).to be_present
        end
    end

    describe 'associations' do
        it 'destroys associated subscriptions when the user is destroyed' do
            user.save!

            Subscription.create!(
                name: 'netflix',
                due_date: '25',
                category: 'streaming',
                price: 59.90,
                user: user
            )

            expect { user.destroy }.to change(Subscription, :count).by(-1)
        end
    end
end
