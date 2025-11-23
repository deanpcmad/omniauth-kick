require 'omniauth-oauth2'
require 'securerandom'
require 'digest'

module OmniAuth
  module Strategies
    class Kick < OmniAuth::Strategies::OAuth2
      DEFAULT_SCOPE = "user:read".freeze

      option :name, "kick"

      option :client_options, {
        site: "https://id.kick.com",
        authorize_url: "/oauth/authorize",
        token_url: "/oauth/token"
      }

      option :access_token_options, {
        header_format: "Bearer %s",
        param_name: "access_token"
      }

      option :authorize_options, [:scope]

      def request_phase
        redirect client.auth_code.
          authorize_url({ redirect_uri: callback_url }.merge(authorize_params)).
          gsub(/%2[b,B]/, "+")
      end

      credentials do
        hash = { "token" => access_token.token }
        if access_token.refresh_token
          hash["refresh_token"] = access_token.refresh_token
        end
        hash["expires_at"] = access_token.expires_at if access_token.expires?
        hash["expires"] = access_token.expires?
        hash
      end

      uid { raw_info["user_id"] }

      info do
        {
          name: raw_info["name"],
          email: raw_info["email"],
          image: raw_info["profile_picture"],
          url: "https://kick.com/#{raw_info['name']}"
        }
      end

      def raw_info
        @raw_info ||=
          access_token.get("https://api.kick.com/public/v1/users").parsed.
          fetch("data").fetch(0)
      end

      def build_access_token
        verifier = code_verifier
        client.auth_code.get_token(
          request.params['code'],
          {
            redirect_uri: callback_url,
            code_verifier: verifier
          }.merge(token_params),
          deep_symbolize(options.auth_token_params)
        )
      end

      def access_token_options
        options.access_token_options.inject({}) { |h,(k,v)| h[k.to_sym] = v; h }
      end

      def callback_url
        return options[:redirect_uri] unless options[:redirect_uri].nil?
        full_host + script_name + callback_path
      end

      def authorize_params
        super.tap do |params|
          options[:authorize_options].each do |k|
            params[k] = request.params[k.to_s] unless [nil, ''].include?(request.params[k.to_s])
          end
          params[:scope] = params[:scope] || DEFAULT_SCOPE
          params[:code_challenge] = generate_code_challenge
          params[:code_challenge_method] = "S256"
        end
      end

      private

      def generate_code_challenge
        verifier = code_verifier
        Digest::SHA256.base64digest(verifier).tr('+/', '-_').tr('=', '')
      end

      def code_verifier
        "To verify PKCE challenge code created"
      end

      def token_params
        {
          grant_type: 'authorization_code',
          client_id: client.id,
          client_secret: client.secret,
          redirect_uri: callback_url
        }
      end

      def deep_symbolize(hash)
        hash.each_with_object({}) do |(key, value), result|
          result[key.to_sym] = value.is_a?(Hash) ? deep_symbolize(value) : value
        end
      end
    end
  end
end
