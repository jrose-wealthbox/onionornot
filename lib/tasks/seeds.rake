namespace :db do
  namespace :seed do
    desc "Dump Headline records (with thumbnails) into db/seeds/ for reload via db:seed"
    task dump_headlines: :environment do
      SeedDumper.new.dump_headlines!
    end
  end
end
