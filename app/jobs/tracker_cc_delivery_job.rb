# frozen_string_literal: true

class TrackerCcDeliveryJob < ApplicationJob
  queue_as :mailers

  # mailer_method: "issue_add" or "issue_edit"
  # user: the context User for locale/headers
  # args: remaining arguments for the mailer method (issue or journal)
  # cc_addresses: array of email strings
  def perform(mailer_method, user, args, cc_addresses)
    raw_mail = Mailer.public_send(mailer_method, user, *args).message
    raw_mail.to = cc_addresses
    raw_mail.deliver
  end
end
