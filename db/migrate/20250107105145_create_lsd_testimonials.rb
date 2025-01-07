class CreateLsdTestimonials < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_testimonials)
      create_table :lsd_testimonials do |t|
        t.text :t_testimonial, null: false
        t.integer :t_flag, null: false, default: 0
        t.string :lang, null: false, default: "en-US"
        t.string :t_author, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_testimonials)
      drop_table :lsd_testimonials
    end
  end
end
