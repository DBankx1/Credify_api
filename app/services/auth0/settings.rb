module Auth0
  # Centralized accessor for Auth0 configuration (config/auth0.yml).
  class Settings
    class << self
      def domain
        config["domain"]
      end

      def client_id
        config["client_id"]
      end

      def client_secret
        config["client_secret"]
      end

      def management_client_id
        config["management_client_id"]
      end

      def management_client_secret
        config["management_client_secret"]
      end

      def default_connection
        config["default_connection"]
      end

      def audience
        config["audience"]
      end

      def base_url
        "https://#{domain}"
      end

      private

      def config
        AUTH0_CONFIG
      end
    end
  end
end
