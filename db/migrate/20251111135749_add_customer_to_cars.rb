class AddCustomerToCars < ActiveRecord::Migration[7.1]
  def change
    add_reference :cars, :customer, foreign_key: true
  end
end
