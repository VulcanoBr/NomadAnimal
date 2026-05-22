class Pet < ApplicationRecord
  belongs_to :customer
  has_many :appointments
  has_many :medical_records
  has_many :pet_change_requests, dependent: :destroy
  has_one_attached :photo 

  enum :gender, { male: 0, female: 1 }

  validates :name, :species, presence: true

  validates :photo, 
    attached: false, # mude para true se a foto for obrigatória
    content_type: [:png, :jpg, :jpeg],
    size: { less_than: 2.megabytes, message: 'deve ter menos de 2MB' }
    
end