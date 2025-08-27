module SpreePaypalExpress
  class Engine < Rails::Engine
    require 'spree/core'
    isolate_namespace Spree
    engine_name 'spree_paypal_express'

    config.autoload_paths += %W(#{config.root}/lib)

    def self.activate
      Dir.glob(File.join(File.dirname(__FILE__), '../../app/**/*_decorator*.rb')) do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end

    config.to_prepare(&method(:activate).to_proc)

    config.after_initialize do |app|
      app.config.spree.payment_methods += [
        Spree::Gateway::PayPalExpress
      ]

      # Add the SSL configuration here
      if Rails.env.development?
        require 'openssl'
        
        PayPal::SDK.configure(
          :http_timeout => 30,
          :ssl_options => {
            :verify_mode => OpenSSL::SSL::VERIFY_PEER,
            :ca_file => nil,
            :ca_path => '/etc/ssl/certs'
          }
        )
      end
    end
  end
end