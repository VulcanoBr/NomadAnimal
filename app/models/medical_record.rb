# app/models/medical_record.rb
class MedicalRecord < ApplicationRecord
  belongs_to :pet
  belongs_to :user

  enum :category, { checkup: 0, vaccine: 1, surgery: 2, exam: 3, observation: 4 }

  validates :title, :date, :category, presence: true
end