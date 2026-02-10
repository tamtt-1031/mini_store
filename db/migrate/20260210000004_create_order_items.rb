class CreateOrderItems < ActiveRecord::Migration[6.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true, index: true
      t.references :product, null: false, foreign_key: true, index: true
      t.string :product_name, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.decimal :subtotal, precision: 10, scale: 2, null: false

      t.timestamps
    end
    
    # Add check constraints
    execute <<-SQL
      ALTER TABLE order_items
      ADD CONSTRAINT check_quantity_positive
      CHECK (quantity > 0);
    SQL
    
    execute <<-SQL
      ALTER TABLE order_items
      ADD CONSTRAINT check_unit_price_non_negative
      CHECK (unit_price >= 0);
    SQL
    
    execute <<-SQL
      ALTER TABLE order_items
      ADD CONSTRAINT check_subtotal_non_negative
      CHECK (subtotal >= 0);
    SQL
    
    # Add composite index for order and product
    add_index :order_items, [:order_id, :product_id]
  end
end
