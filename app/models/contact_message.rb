# app/models/contact_message.rb
# Form Object - não precisa de migration, não salva no banco
class ContactMessage
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :name, :string
  attribute :email, :string
  attribute :phone, :string
  attribute :subject, :string
  attribute :message, :string

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :subject, presence: true, length: { minimum: 5, maximum: 200 }
  validates :message, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :phone, format: { with: /\A\(\d{2}\)\s?\d{4,5}-?\d{4}\z/ }, allow_blank: true
end