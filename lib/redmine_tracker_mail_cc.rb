# frozen_string_literal: true

module RedmineTrackerMailCc
  module TrackerPatch
    def self.included(base)
      base.safe_attributes 'mail_cc'
    end
  end

  # Patches the Mailer class methods to send a single CC email
  # to tracker CC addresses after normal user notifications.
  module MailerClassPatch
    def deliver_issue_add(issue)
      super
      cc_addresses = tracker_cc_addresses(issue)
      return if cc_addresses.empty?

      TrackerCcDeliveryJob.perform_later(
        :issue_add, issue.author, [issue], cc_addresses
      )
    end

    def deliver_issue_edit(journal)
      super
      issue = journal.journalized
      cc_addresses = tracker_cc_addresses(issue)
      return if cc_addresses.empty?
      return unless journal.notes? || journal.visible_details.any?

      TrackerCcDeliveryJob.perform_later(
        :issue_edit, journal.user, [journal], cc_addresses
      )
    end

    private

    def tracker_cc_addresses(issue)
      return [] unless issue.tracker.respond_to?(:mail_cc)

      mail_cc = issue.tracker.mail_cc.to_s.strip
      return [] if mail_cc.empty?

      mail_cc.split(/[,;]/).map(&:strip).reject(&:empty?)
    end
  end
end

if defined?(Deface)
  Deface::Override.new(
    virtual_path: 'trackers/_form',
    name: 'add_mail_cc_to_tracker_form',
    insert_after: 'p:first-of-type',
    text: '<p><%= f.text_field :mail_cc, size: 60 %></p>'
  )
end
