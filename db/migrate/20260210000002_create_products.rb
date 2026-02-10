class CreateProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :stock_quantity, null: false, default: 0
      t.boolean :published, null: false, default: false
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :products, :published
    add_index :products, [:category_id, :published]
    
    # Check constraints for data integrity
    execute <<-SQL
      ALTER TABLE products
      ADD CONSTRAINT check_price_positive
      CHECK (price >= 0)
    SQL
    
    execute <<-SQL
      ALTER TABLE products
      ADD CONSTRAINT check_stock_non_negative
      CHECK (stock_quantity >= 0)
    SQL
  end
end
