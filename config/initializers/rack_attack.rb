# config/initializers/rack_attack.rb
class Rack::Attack
  # Throttle all requests by IP (60rpm)
  #
  # Key: "rack::attack:#{Time.now.to_i/:period}:req/ip:#{req.ip}"
  throttle('req/ip', limit: 300, period: 5.minutes) do |req|
    req.ip
  end

  # Throttle POST requests to /admin/sign_in by IP address
  #
  # Key: "rack::attack:#{Time.now.to_i/:period}:logins/ip:#{req.ip}"
  throttle('logins/ip', limit: 20, period: 1.minute) do |req|
    if req.path == '/admins/sign_in' && req.post?
      req.ip
    end
  end

  # Throttle POST requests to /admin/sign_in by email param
  #
  # Key: "rack::attack:#{Time.now.to_i/:period}:logins/email:#{normalized_email}"
  #
  # Note: This creates a problem where a malicious user could intentionally
  # throttle logins for another user and force their login requests to be
  # denied, but that's not very common and shouldn't happen to you. (Knock
  # on wood!)
  throttle('logins/email', limit: 20, period: 1.minute) do |req|
    if req.path == '/admins/sign_in' && req.post?
      # Normalize the email, using the same logic as your authentication process, to
      # protect against rate limit bypasses. Return the email as a discriminator.
      #
      # See the Devise Paranoid Mode (https://github.com/plataformatec/devise/wiki/How-To:-Use-paranoid-mode,-avoid-user-enumeration-on-login)
      req.params['admin']['email'].to_s.downcase.gsub(/\s+/, "")
    end
  end

  ### Custom Throttle Response ###
  # By default, Rack::Attack returns an HTTP 429 for throttled responses,
  # which is perfect as it's the appropriate HTTP status code.
  #
  # If you want to return 503 instead of 429, you can do so using the following:
  # self.throttled_response = lambda do |env|
  #   [ 503,  # status
  #     {},   # headers
  #     ['']] # body
  # end
end
