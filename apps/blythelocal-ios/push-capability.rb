# Turns on Push Notifications for the app's ID in the Apple developer account, if it is not on yet. Run by the build, with the same key that signs.
require 'openssl'; require 'json'; require 'net/http'; require 'base64'
APP = 'com.brianward.blythelocal'
def b64(s)
  Base64.urlsafe_encode64(s, padding: false)
end
now = Time.now.to_i
head = b64({ alg: 'ES256', kid: ENV['ASC_KEY_ID'], typ: 'JWT' }.to_json) + '.' + b64({ iss: ENV['ASC_ISSUER_ID'], iat: now, exp: now + 600, aud: 'appstoreconnect-v1' }.to_json)
der = OpenSSL::PKey.read(File.read(ENV['KEY_PATH'])).sign(OpenSSL::Digest.new('SHA256'), head)
TOKEN = head + '.' + b64(OpenSSL::ASN1.decode(der).value.map { |n| n.value.to_s(2).rjust(32, "\x00".b) }.join)
def call(req)
  req['Authorization'] = 'Bearer ' + TOKEN; req['Content-Type'] = 'application/json'
  res = Net::HTTP.start('api.appstoreconnect.apple.com', 443, use_ssl: true, read_timeout: 60) { |c| c.request(req) }
  abort "Apple answered #{res.code}: #{res.body.to_s[0, 400]}" unless res.code.to_i.between?(200, 299)
  JSON.parse(res.body)
end
row = call(Net::HTTP::Get.new("/v1/bundleIds?filter%5Bidentifier%5D=#{APP}&limit=200"))['data'].find { |d| d['attributes']['identifier'] == APP } or abort 'The app ID was not found.'
have = call(Net::HTTP::Get.new("/v1/bundleIds/#{row['id']}/bundleIdCapabilities"))['data'].map { |d| d['attributes']['capabilityType'] }
if have.include?('PUSH_NOTIFICATIONS')
  puts 'Push Notifications are already on for the app ID.'
else
  post = Net::HTTP::Post.new('/v1/bundleIdCapabilities')
  post.body = { data: { type: 'bundleIdCapabilities', attributes: { capabilityType: 'PUSH_NOTIFICATIONS' }, relationships: { bundleId: { data: { type: 'bundleIds', id: row['id'] } } } } }.to_json
  call(post); puts 'Turned on Push Notifications for the app ID.'
end
