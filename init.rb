# frozen_string_literal: true

require_relative 'lib/redmine_tracker_mail_cc'

Redmine::Plugin.register :redmine_tracker_mail_cc do
  name 'Tracker Mail CC'
  author 'Codex'
  description 'Adds per-tracker CC addresses for issue notifications.'
  version '0.2.0'
  requires_redmine version_or_higher: '6.0.0'
end

begin
  require 'deface'
rescue LoadError
  Rails.logger.warn('redmine_tracker_mail_cc: Deface not available; view injection disabled')
end

require_dependency 'tracker'
require_dependency 'mailer'

unless Tracker.included_modules.include?(RedmineTrackerMailCc::TrackerPatch)
  Tracker.include RedmineTrackerMailCc::TrackerPatch
end

unless Mailer.singleton_class.ancestors.include?(RedmineTrackerMailCc::MailerClassPatch)
  Mailer.singleton_class.prepend RedmineTrackerMailCc::MailerClassPatch
end

Rails.application.config.to_prepare do
  require_dependency 'tracker'
  require_dependency 'mailer'

  unless Tracker.included_modules.include?(RedmineTrackerMailCc::TrackerPatch)
    Tracker.include RedmineTrackerMailCc::TrackerPatch
  end

  unless Mailer.singleton_class.ancestors.include?(RedmineTrackerMailCc::MailerClassPatch)
    Mailer.singleton_class.prepend RedmineTrackerMailCc::MailerClassPatch
  end
end
