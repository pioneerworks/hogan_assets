module HoganAssets
  class Engine < ::Rails::Engine
    # Wrapper class to adapt Tilt::Template API to Sprockets 4 transformer API
    class TiltTransformer
      # Scope object that mimics Sprockets 3 API for Tilt templates
      class Scope
        attr_reader :logical_path, :pathname

        def initialize(input)
          @logical_path = input[:name]
          @pathname = Pathname.new(input[:filename])
        end
      end

      def self.call(input)
        scope = Scope.new(input)
        tilt = HoganAssets::Tilt.new { input[:data] }
        { data: tilt.render(scope) }
      end
    end

    initializer 'sprockets.hogan', group: :all do |_app|
      HoganAssets::Config.load_yml! if HoganAssets::Config.yml_exists?
      Rails.application.config.assets.configure do |env|
        HoganAssets::Config.template_extensions.each do |ext|
          env.register_mime_type "text/#{ext}", extensions: [".#{ext}"]
          env.register_transformer "text/#{ext}", "application/javascript", TiltTransformer
        end
      end
    end
  end
end
