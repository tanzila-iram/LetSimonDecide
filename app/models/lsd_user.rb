class LsdUser < ApplicationRecord
  attr_accessor :login_confirm

  acts_as_paranoid
  has_many :lsd_currentsituations, class_name: "LsdCurrentsituation", foreign_key: "lsd_users_id"
  has_many :lsd_decisionstyle, class_name: "LsdDecisionstyle", foreign_key: "lsd_users_id"
  has_many :lsd_decisionlikes, foreign_key: "lsd_users_id", dependent: :destroy
  has_many :lsd_simoncomments, dependent: :destroy
  has_many :lsd_simoncomments, class_name: "LsdSimoncomment", foreign_key: "lsd_users_id"
  has_many :lsd_goals, class_name: "LsdGoal", foreign_key: "lsd_users_id"
  has_many :lsd_favoriteactivities, class_name: "LsdFavoriteactivity", foreign_key: "lsd_users_id"


  has_one :lsd_userprofile, foreign_key: :id, dependent: :destroy
  has_one :lsd_personalitytype, dependent: :destroy
  has_one :lsd_personalitytype, class_name: "LsdPersonalitytype", foreign_key: "lsd_users_id"
  has_many :lsd_decisions, class_name: "LsdDecision", foreign_key: "lsd_users_id"
  has_many :payments, dependent: :nullify

  # Lazily create or fetch a Stripe Customer
  def stripe_customer_id!
    return stripe_customer_id if stripe_customer_id.present?

    customer = Stripe::Customer.create(
      email: login,
      metadata: { lsd_user_id: id }
    )

    # Bypass other validations so we don’t hit login_confirm checks:
    update_column(:stripe_customer_id, customer.id)

    customer.id
  end

   # true if they’ve ever completed at least one payment
   # scope for users who have at least one succeeded payment
  scope :paid, -> { joins(:payments).merge(Payment.succeeded).distinct }

  def paid?
    payments.succeeded.exists?
  end

  # the most‐recent successful plan
  def active_plan
    last = payments.succeeded.order(updated_at: :desc).first
    last&.payment_plan
  end

  # when was their last successful payment?
  def last_paid_at
    payments.succeeded.order(updated_at: :desc).limit(1).pluck(:updated_at).first
  end
 
  scope :with_profile_and_decision_counts, -> {
    with_deleted
      .includes(:lsd_userprofile)
      .joins(<<~SQL)
        LEFT JOIN (
          SELECT lsd_users_id,
                 COUNT(*) AS decisions_count
          FROM lsd_decisions
          GROUP BY lsd_users_id
        ) dc ON dc.lsd_users_id = lsd_users.id
      SQL
      .select(<<~SQL.squish)
        lsd_users.*,
        COALESCE(dc.decisions_count, 0) AS decisions_count
      SQL
  }

  # Validations
  validates :login, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" }
  # validates :user_password, presence: true, length: { minimum: 8, maximum: 128 }, format: { with: /\A[a-zA-Z0-9!@#$%^&*()_+{}\[\]:;'"<>,.?\/\\|`~\-]+\z/, message: "must include only valid characters" }
  # validates :salt, presence: true
  # validates :user_email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" }

  # Custom validation for email confirmation
  validate :emails_should_match
  validate :passwords_should_match
  # enum user_lang: { en_US: "en-US", es_MX: "es-MX" }, _suffix: true
  # enum user_role: { admin: "Admin", user: "User", general: "General", partner: "Partner" }, _suffix: true

  # validates :user_lang, presence: true # , inclusion: { in: user_langs.keys }
  # validates :user_role, presence: true # , inclusion: { in: user_roles.keys }

  ## Hear About Us
  # enum user_hearaboutus: {
  #   opt_hear_about_us_email: "opt_hear_about_us_email",
  #   opt_hear_about_us_friend: "opt_hear_about_us_friend",
  #   opt_hear_about_us_other: "opt_hear_about_us_other",
  #   opt_hear_about_us_webadvertising: "opt_hear_about_us_webadvertising",
  #   opt_hear_about_us_tradeshow: "opt_hear_about_us_tradeshow",
  #   opt_hear_about_us_article: "opt_hear_about_us_article",
  #   opt_hear_about_us_searchengine: "opt_hear_about_us_searchengine",
  #   opt_hear_about_us_printadvertising: "opt_hear_about_us_printadvertising",
  #   opt_hear_about_us_iphone: "opt_hear_about_us_iphone",
  #   opt_hear_about_us_telephone: "opt_hear_about_us_telephone",
  #   opt_hear_about_facebook: "opt_hear_about_facebook"
  # }, _suffix: true

  # enum user_sectioncomeback: {
  #   lsd_lifeprofiles: "lsd_lifeprofiles",
  #   lsd_goals: "lsd_goals",
  #   lsd_currentsituations: "lsd_currentsituations",
  #   lsd_personalitytypes: "lsd_personalitytypes",
  #   lsd_favoriteactivities: "lsd_favoriteactivities",
  #   lsd_decisionstyles: "lsd_decisionstyles"
  # }, _suffix: true

  # # validates :user_hearaboutus, presence: true, inclusion: { in: user_hearaboutuses.keys }
  # validates :user_activation_notification_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # validates :state, presence: true, inclusion: { in: %w[active pending suspended], message: "%{value} is not a valid state" }

  # ## Optional Fields
  # validates :facebook_user_id, allow_nil: true, format: { with: /\A\d*\z/, message: "must contain only numeric characters" }
  # validates :activationcode, length: { maximum: 64 }, allow_nil: true
  # validates :password,
  # presence: true,
  # length: { within: 8..128 }, # Increase length for stronger passwords
  # format: {
  #   with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*()_+{}\[\]:;'"<>,.?\/\\|`~\-]).{8,128}\z/,
  #   message: "must include at least one lowercase letter, one uppercase letter, one digit, and one special character"
  # },
  # if: :password_required?

  # Callback to encrypt password before saving
  # before_commit :encrypt_password
  before_save :encrypt_password_to

  after_create :create_profile

  STATES = %w[active pending blocked].freeze
  validates :state,
            presence: true,
            inclusion: { in: STATES, message: "%{value} is not a valid state" }

  HEAR_ABOUT_US_OPTIONS = [
    ['Tradeshow', 'opt_hear_about_us_tradeshow'],
    ['Article',   'opt_hear_about_us_article'],
    ['Friend',    'opt_hear_about_us_friend'],
    ['Search',    'opt_hear_about_us_searchengine'],
    ['Web Ad',    'opt_hear_about_us_webadvertising'],
    ['Print Ad',  'opt_hear_about_us_printadvertising'],
    ['Phone',     'opt_hear_about_us_telephone'],
    ['Email',     'opt_hear_about_us_email'],
    ['Facebook',  'opt_hear_about_facebook'],
    ['Other',     'opt_hear_about_us_other']
  ].freeze

  validates :user_hearaboutus,
            presence: true,
            inclusion: {
              in: HEAR_ABOUT_US_OPTIONS.map(&:last),
              message: "%{value} is not a valid source"
            }          

  # Add blocking methods
  def block!
   update_columns(state: 'blocked', blocked_at: Time.current)
  end

  def unblock!
    update_columns(state: 'active', blocked_at: nil)
  end

  def blocked?
    state == 'blocked'
  end

  def can_login?
    state == 'active'
  end

  # Update ransackable attributes to include blocked_at
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id login state user_activationdate user_creationdate blocked_at
    ]
  end
  def encrypt_password_to
    return if password.blank?

    self.salt = Digest::SHA1.hexdigest(Time.now.to_s + login) if new_record?
    self.user_password = encrypt(password)
  end

  # Strong Parameters: Ensure only allowed attributes can be mass-assigned
  attr_accessor :password, :password_confirmation, :accept_terms

  # Encrypts some data with the salt.
  def self.encrypt(password, salt)
    Digest::SHA1.hexdigest(salt + password)
  end

  # Authenticates a user by their login name and unencrypted password.
  def self.authenticate(login, password)
    user = find_by(login: login)
    user && user.authenticated?(password) ? user : nil
  end

  # Encrypt the password with the user salt
  def encrypt(password)
    self.class.encrypt(password, salt)
  end

  # Check if the password matches the encrypted password
  def authenticated?(password)
    user_password == encrypt(password)
  end

  def remember_token?
    remember_token_expires_at.present? && Time.current < remember_token_expires_at
  end

  # Methods for remembering users between browser sessions
  def remember_me
    remember_me_for(2.weeks)
  end

  def remember_me_for(time)
    remember_me_until(time.from_now.utc)
  end

  def remember_me_until(time)
    self.remember_token_expires_at = time
    self.remember_token = encrypt("#{login}--#{remember_token_expires_at}")
    save(validate: false)
  end

  def forget_me
    self.remember_token_expires_at = nil
    self.remember_token = nil
    save(validate: false)
  end

  # Generate a random password
  def self.rand_password
    Array.new(5) { rand(256) }.pack("C*").unpack("H*").first
  end

  # Encrypt the password and return the encrypted password
  def self.encrypt_updatepswd(user_hash)
    user_hash["salt"] = Digest::SHA1.hexdigest(Time.now.to_s + user_hash["login"])
    encrypt(user_hash["pswd"], user_hash["salt"])
  end

  def self.update_comeback(section, user)
    where(id: user).update_all(user_sectioncomeback: section.to_s)
  end

  def recently_activated?
    @activated
  end

  # User activation methods
  class ActivationCodeNotFound < StandardError; end
  class AlreadyActivated < StandardError
    attr_reader :user, :message
    def initialize(user, message = nil)
      @message, @user = message, user
    end
  end

  # Finds the user with the corresponding activation code, activates their account and returns the user.
  def self.find_and_activate(activation_code)
    raise ArgumentError if activation_code.nil?

    user = find_by(activationcode: activation_code)
    raise ActivationCodeNotFound if user.nil?
    raise AlreadyActivated.new(user) if user.recently_activated?

    user.activate
    user
  end

  # Generate a random activation code
  def self.make_activation_code
    Digest::SHA1.hexdigest(Time.now.to_s.split(//).sort_by { rand }.join)
  end

  # Check session method
  def self.check_session(user_id, simonURL)
    user_id.nil? ? "#{simonURL}lsd_sessions/new" : 0
  end

  # Generate a unique code for iPhone
  def self.make_code_iphone
    Digest::SHA1.hexdigest(Time.now.to_s)
  end

  # Activate user account
  def activate
    @activated = true
    self.activationcode = ""
    self.state = "active"
    self.user_activationdate = DateTime.now.to_s
    save
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[
      id login state user_activationdate user_creationdate
    ]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[
      lsd_currentsituations
      lsd_decisionlikes
      lsd_decisions
      lsd_decisionstyle
      lsd_favoriteactivities
      lsd_goals
      lsd_personalitytype
      lsd_simoncomments
      lsd_userprofile
      payments
    ]
  end

  def create_profile
    # Only create a profile if none exists
    unless LsdUserprofile.exists?(id: self.id)
      LsdUserprofile.create(
        id: self.id,
        up_publicname: self.login,
        up_language: self.user_lang || "en-US",
        up_countrycode: "opt_country_united_states",
        up_gender: "No-specified",
        up_panelparticipate: 2,
        up_birthday: '1900-01-01' # or another sensible default
      )
    end
  end

  protected

  # Encrypt the password before saving
  def encrypt_password
    return if password.blank?

    self.salt = Digest::SHA1.hexdigest(Time.now.to_s + login) if new_record?
    self.user_password = encrypt(password)
  end

  # Check if password is required
  def password_required?
    new_record? || password.present? || password_confirmation.present?
  end

  def emails_should_match
    if login.present? && login != login_confirm
      errors.add(:login_confirm, "The e-mail and confirm e-mail address  must be the same")
    end
  end

  def passwords_should_match
    if password.present? && password != password_confirmation
      errors.add(:password_confirmation, "The password and confirm password must be the same")
    end
  end
end
