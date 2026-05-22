# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_12_202156) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "appointments", force: :cascade do |t|
    t.string "cancellation_reason"
    t.datetime "cancelled_at"
    t.string "cancelled_by"
    t.datetime "completed_at"
    t.string "completed_by"
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.bigint "employee_id"
    t.datetime "ends_at"
    t.bigint "pet_id", null: false
    t.bigint "sale_id"
    t.bigint "service_id", null: false
    t.datetime "starts_at", null: false
    t.integer "status", default: 0
    t.decimal "total_price", precision: 10, scale: 2
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_appointments_on_customer_id"
    t.index ["employee_id"], name: "index_appointments_on_employee_id"
    t.index ["pet_id"], name: "index_appointments_on_pet_id"
    t.index ["sale_id"], name: "index_appointments_on_sale_id"
    t.index ["service_id"], name: "index_appointments_on_service_id"
  end

  create_table "categories", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
  end

  create_table "customers", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "city"
    t.string "complement"
    t.string "cpf"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "neighborhood"
    t.string "number"
    t.string "phone"
    t.string "state"
    t.string "street"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "zip_code"
    t.index ["cpf"], name: "index_customers_on_cpf", unique: true
    t.index ["user_id"], name: "index_customers_on_user_id"
  end

  create_table "financial_transactions", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.string "description"
    t.datetime "paid_at"
    t.integer "payment_method", null: false
    t.bigint "sale_id"
    t.integer "transaction_type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["sale_id"], name: "index_financial_transactions_on_sale_id"
    t.index ["user_id"], name: "index_financial_transactions_on_user_id"
  end

  create_table "medical_records", force: :cascade do |t|
    t.integer "category", default: 0
    t.datetime "created_at", null: false
    t.datetime "date", null: false
    t.text "description"
    t.bigint "pet_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["pet_id"], name: "index_medical_records_on_pet_id"
    t.index ["user_id"], name: "index_medical_records_on_user_id"
  end

  create_table "pet_change_requests", force: :cascade do |t|
    t.text "admin_notes"
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.bigint "pet_id", null: false
    t.datetime "processed_at"
    t.bigint "processed_by_id"
    t.jsonb "proposed_changes", default: {}
    t.integer "request_type", null: false
    t.integer "status", default: 0
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_pet_change_requests_on_customer_id"
    t.index ["pet_id"], name: "index_pet_change_requests_on_pet_id"
    t.index ["processed_by_id"], name: "index_pet_change_requests_on_processed_by_id"
  end

  create_table "pets", force: :cascade do |t|
    t.date "birth_date"
    t.string "breed"
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.integer "gender", default: 0
    t.string "name", null: false
    t.text "observations"
    t.string "species"
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 5, scale: 2
    t.index ["customer_id"], name: "index_pets_on_customer_id"
  end

  create_table "products", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "brand"
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.string "description"
    t.integer "min_stock_level", default: 5
    t.string "name", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "sku"
    t.integer "stock_quantity", default: 0
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
  end

  create_table "sale_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "itemable_id", null: false
    t.string "itemable_type", null: false
    t.integer "quantity", default: 1
    t.bigint "sale_id", null: false
    t.decimal "unit_price", precision: 10, scale: 2
    t.datetime "updated_at", null: false
    t.index ["itemable_type", "itemable_id"], name: "index_sale_items_on_itemable"
    t.index ["sale_id"], name: "index_sale_items_on_sale_id"
  end

  create_table "sales", force: :cascade do |t|
    t.bigint "appointment_id"
    t.datetime "cancelled_at"
    t.string "cancelled_by"
    t.datetime "created_at", null: false
    t.bigint "customer_id"
    t.decimal "discount_amount", precision: 10, scale: 2, default: "0.0"
    t.datetime "refunded_at"
    t.string "refunded_by"
    t.integer "status", default: 0
    t.decimal "total_amount", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["appointment_id"], name: "index_sales_on_appointment_id"
    t.index ["customer_id"], name: "index_sales_on_customer_id"
    t.index ["user_id"], name: "index_sales_on_user_id"
  end

  create_table "service_expertises", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "service_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["service_id"], name: "index_service_expertises_on_service_id"
    t.index ["user_id"], name: "index_service_expertises_on_user_id"
  end

  create_table "services", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_minutes", default: 30
    t.string "name"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "service_type", default: "grooming", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stock_movements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "movement_type", null: false
    t.string "note"
    t.bigint "product_id", null: false
    t.integer "quantity", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["product_id"], name: "index_stock_movements_on_product_id"
    t.index ["user_id"], name: "index_stock_movements_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "function", default: "3", null: false
    t.datetime "last_login_at"
    t.string "password_digest", null: false
    t.integer "role", default: 1, null: false
    t.datetime "updated_at", null: false
    t.boolean "verified", default: false, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "appointments", "customers"
  add_foreign_key "appointments", "pets"
  add_foreign_key "appointments", "sales"
  add_foreign_key "appointments", "services"
  add_foreign_key "appointments", "users", column: "employee_id"
  add_foreign_key "customers", "users"
  add_foreign_key "financial_transactions", "sales"
  add_foreign_key "financial_transactions", "users"
  add_foreign_key "medical_records", "pets"
  add_foreign_key "medical_records", "users"
  add_foreign_key "pet_change_requests", "customers"
  add_foreign_key "pet_change_requests", "pets"
  add_foreign_key "pet_change_requests", "users", column: "processed_by_id"
  add_foreign_key "pets", "customers"
  add_foreign_key "products", "categories"
  add_foreign_key "sale_items", "sales"
  add_foreign_key "sales", "appointments"
  add_foreign_key "sales", "customers"
  add_foreign_key "sales", "users"
  add_foreign_key "service_expertises", "services"
  add_foreign_key "service_expertises", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "stock_movements", "products"
  add_foreign_key "stock_movements", "users"
end
