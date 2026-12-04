# Keep Forms-specific mailers on the in-memory adapter during the test suite.
# ActionMailer::Base is configured for :test, but these subclasses otherwise
# retain their SMTP setting and attempt external delivery from isolated CI.
RSpec.configure do |config|
  config.before(:suite) do
    [ApplicationMailer, FormSubmissionMailer, SubmissionConfirmationMailer, SubmissionBatchMailer].each do |mailer|
      mailer.delivery_method = :test
    end
  end
end
