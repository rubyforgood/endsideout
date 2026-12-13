# frozen_string_literal: true

Resend.api_key =  Rails.application.credentials.fetch(:resend, :api_key)
