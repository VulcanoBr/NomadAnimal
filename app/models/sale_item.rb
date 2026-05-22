class SaleItem < ApplicationRecord
  belongs_to :sale
  belongs_to :itemable, polymorphic: true # Aceita Product ou Service
end