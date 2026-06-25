class User < ApplicationRecord
  has_many :contacts, dependent: :destroy

  before_validation { self.api_key ||= SecureRandom.hex(32) }

  validates :name,    presence: true
  validates :email,   presence: true, uniqueness: true
  validates :api_key, presence: true, uniqueness: true

  def self.find_or_create_from_github(auth)
    email = auth.info.email.to_s.downcase

    user = find_by(github_uid: auth.uid.to_s) || find_by(email: email)

    if user
      user.update!(
        github_uid: auth.uid.to_s,
        name:       auth.info.name.presence || auth.info.nickname,
        email:      email
      )
    else
      user = create!(
        github_uid: auth.uid.to_s,
        name:       auth.info.name.presence || auth.info.nickname,
        email:      email
      )
    end

    user
  end

  def regenerate_api_key!
    update!(api_key: SecureRandom.hex(32))
  end
end
