require "rails_helper"

RSpec.describe HostPatterns do
  subject(:patterns) { described_class::DEFAULT_HOST_PATTERNS }

  def permitted?(hostname)
    patterns.any? { |pattern| pattern.match?(hostname) }
  end

  it "permits the canonical GOV.UH Forms submission service" do
    expect(permitted?("submit.forms.service.gov.uhrblx.com")).to be(true)
  end

  it "permits forms routed through the main GOV.UH website" do
    expect(permitted?("www.gov.uhrblx.com")).to be(true)
  end

  it "permits named private and review service hosts" do
    expect(permitted?("submit.preview.forms.service.gov.uhrblx.com")).to be(true)
    expect(permitted?("submit.internal.preview.forms.service.gov.uhrblx.com")).to be(true)
    expect(permitted?("pr-17.submit.review.forms.service.gov.uhrblx.com")).to be(true)
  end

  it "does not permit obsolete UK service hosts" do
    expect(permitted?("submit.forms.service.gov.uk")).to be(false)
  end

  it "does not permit prefix or suffix host spoofing" do
    expect(permitted?("evilsubmit.forms.service.gov.uhrblx.com")).to be(false)
    expect(permitted?("submit.forms.service.gov.uhrblx.com.evil.example")).to be(false)
    expect(permitted?("www.gov.uhrblx.com.evil.example")).to be(false)
  end
end
