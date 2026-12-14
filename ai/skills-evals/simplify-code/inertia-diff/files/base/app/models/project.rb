class Project < ApplicationRecord
  has_many :tasks, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :members, through: :memberships, source: :user
end
