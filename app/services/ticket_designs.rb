# Registry of the ticket designs an admin can choose from in Settings.
# To add one: subclass TicketDesigns::Base and list it here.
module TicketDesigns
  DEFAULT = "giraffe"

  def self.all
    { "giraffe" => Giraffe, "elephant" => Elephant }
  end

  def self.key?(key)
    all.key?(key)
  end

  def self.fetch(key)
    all.fetch(key)
  end
end
