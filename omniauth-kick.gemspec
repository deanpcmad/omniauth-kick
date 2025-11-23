# coding: utf-8
lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'omniauth/kick/version'

Gem::Specification.new do |spec|
  spec.name          = "omniauth-kick"
  spec.version       = OmniAuth::Kick::VERSION
  spec.authors       = ["Dean Perry"]
  spec.email         = ["dean@deanpcmad.com"]
  spec.summary       = "Kick OAuth2 Strategy for OmniAuth"
  spec.homepage      = "https://github.com/deanpcmad/omniauth-kick"
  spec.license       = "MIT"

  spec.files         = `git ls-files`.split($/)
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency 'omniauth-oauth2', '~> 1.8'
end
