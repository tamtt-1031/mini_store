class CreateOrders < ActiveRecord::Migration[6.1]
  def change
    create_table :orders do |t|
      t.string :order_number, null: false
      t.string :customer_name, null: false
      t.string :customer_email, null: false
      t.string :customer_phone, null: false
      t.text :shipping_address, null: false
      t.decimal :total_amount, precision: 10, scale: 2, null: false
      t.string :payment_status, null: false, default: 'pending'
      t.string :order_status, null: false, default: 'pending'

      t.timestamps
    end
    
    add_index :orders, :order_number, unique: true
    add_index :orders, :customer_email
    add_index :orders, :order_status
    add_index :orders, :created_at
  end
end
