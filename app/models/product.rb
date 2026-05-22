# app/models/product.rb
class Product < ApplicationRecord
  belongs_to :category
  has_many :sale_items, as: :itemable
  has_many :stock_movements, dependent: :destroy

  validates :name, :price, :stock_quantity, presence: true
  validates :sku, uniqueness: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  
  scope :low_stock, -> { where("stock_quantity <= min_stock_level") }
  scope :out_of_stock, -> { where("stock_quantity <= 0") }

  def available?
    stock_quantity > 0
  end

  def low_stock?
    return false if stock_quantity.nil? || min_stock_level.nil?
    stock_quantity <= min_stock_level
  end

  def in_stock?
    return false if stock_quantity.nil? || min_stock_level.nil?
    stock_quantity > 0
  end



end

