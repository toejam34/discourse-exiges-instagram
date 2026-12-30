# frozen_string_literal: true

module Jobs
  class ExigesInstagramImport < ::Jobs::Scheduled
    every 30.minutes
    cluster_concurrency 1

    def execute(_args)
      ::ExigesInstagram::Importer.new.run
    end
  end
end
