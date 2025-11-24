class AddDetailsToCars < ActiveRecord::Migration[7.1]
  def change
    add_column :cars, :color, :string
    add_column :cars, :year, :integer
    add_column :cars, :owner_name, :string
  end
end
