require 'rails_helper'

RSpec.describe DashboardStatistics do
  describe '#call' do
    subject { described_class.new.call }

    context 'with no data' do
      it 'returns zero statistics' do
        expect(subject).to eq({
                                total_orders: 0,
                                pending_orders: 0,
                                total_revenue: 0,
                                total_products: 0,
                                low_stock_count: 0,
                                out_of_stock_count: 0,
                                today_orders: 0,
                                today_revenue: 0
                              })
      end
    end

    context 'with existing data' do
      before do
        # Create products
        create_list(:product, 5, stock_quantity: 50)
        create_list(:product, 3, stock_quantity: 5, published: true) # low stock
        create_list(:product, 2, stock_quantity: 0, published: true) # out of stock

        # Create orders from yesterday
        create_list(:order, 10, order_status: 'delivered', total_amount: 100, created_at: 1.day.ago)
        create_list(:order, 5, order_status: 'pending', total_amount: 50, created_at: 1.day.ago)
        create_list(:order, 3, order_status: 'cancelled', total_amount: 75, created_at: 1.day.ago)

        # Create today's orders
        create(:order, order_status: 'delivered', total_amount: 200, created_at: Time.current)
        create(:order, order_status: 'delivered', total_amount: 300, created_at: Time.current)
        create(:order, order_status: 'pending', total_amount: 150, created_at: Time.current)
      end

      it 'calculates total orders correctly' do
        expect(subject[:total_orders]).to eq(21) # 10 + 5 + 3 + 3 today
      end

      it 'calculates pending orders correctly' do
        expect(subject[:pending_orders]).to eq(6) # 5 + 1 today
      end

      it 'calculates total revenue correctly (completed orders only)' do
        expect(subject[:total_revenue]).to eq(1500) # (10 * 100) + (2 * 200 + 300 today)
      end

      it 'calculates total products correctly' do
        expect(subject[:total_products]).to eq(10) # 5 + 3 + 2
      end

      it 'calculates low stock count correctly' do
        expect(subject[:low_stock_count]).to eq(3)
      end

      it 'calculates out of stock count correctly' do
        expect(subject[:out_of_stock_count]).to eq(2)
      end

      it 'calculates today orders correctly' do
        expect(subject[:today_orders]).to eq(3)
      end

      it 'calculates today revenue correctly (completed only)' do
        expect(subject[:today_revenue]).to eq(500) # 200 + 300
      end
    end

    context 'with edge cases' do
      it 'handles products with exactly 10 stock as low stock' do
        create(:product, stock_quantity: 10, published: true)
        create(:product, stock_quantity: 11, published: true)

        expect(subject[:low_stock_count]).to eq(1)
      end

      it 'only counts published products for stock alerts' do
        create(:product, stock_quantity: 5, published: true)
        create(:product, stock_quantity: 5, published: false) # draft - should not count
        create(:product, stock_quantity: 0, published: true)
        create(:product, stock_quantity: 0, published: false) # draft - should not count

        expect(subject[:low_stock_count]).to eq(1)
        expect(subject[:out_of_stock_count]).to eq(1)
      end

      it 'handles orders from different time zones' do
        # Ensure we're testing timezone boundaries
        Time.use_zone('UTC') do
          create(:order, order_status: 'delivered', total_amount: 100, created_at: Time.zone.today.beginning_of_day)
          create(:order, order_status: 'delivered', total_amount: 200,
                         created_at: Time.zone.today.end_of_day - 1.minute)
          create(:order, order_status: 'delivered', total_amount: 300, created_at: Time.zone.yesterday.end_of_day)

          expect(subject[:today_orders]).to eq(2)
          expect(subject[:today_revenue]).to eq(300)
        end
      end
    end
  end
end
