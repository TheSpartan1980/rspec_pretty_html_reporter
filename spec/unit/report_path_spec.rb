# frozen_string_literal: true

require_relative 'spec_helper'
require 'stringio'
require 'tmpdir'

# The report directory is emptied with FileUtils.rm_rf, so a dangerous REPORT_PATH has to stop the
# run rather than be followed. The home directory stands in for the dangerous path here, so the test
# never depends on a real one.
RSpec.describe 'the report path guard' do
  around do |example|
    Dir.mktmpdir do |dir|
      @dangerous_path = dir
      File.write(File.join(dir, 'keep-me.txt'), 'not a report')
      example.run
    end
  end

  it 'refuses a REPORT_PATH that resolves to the home directory and deletes nothing' do
    allow(Dir).to receive(:home).and_return(@dangerous_path)
    stub_const('RspecPrettyHtmlReporter::REPORT_PATH', @dangerous_path)

    expect { RspecPrettyHtmlReporter.new(StringIO.new) }.to raise_error(ArgumentError, /home directory/)
    expect(File.read(File.join(@dangerous_path, 'keep-me.txt'))).to eq('not a report')
  end
end
