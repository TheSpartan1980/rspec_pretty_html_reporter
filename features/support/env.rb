# frozen_string_literal: true

require 'byebug'
require 'capybara'
require 'capybara/cucumber'
require 'cucumber'
require 'fig_newton'
require 'selenium-webdriver'
require_relative 'test_helper'

Fig = FigNewton
Fig.yml_directory = 'fixtures'

TestHelper.remove_report_dir(FigNewton.reports_dir)
# The unit tests live under spec/unit and are run by `rake spec`; the report must only cover the fixtures.
system("REPORT_PATH=#{FigNewton.test_report_path} bundle exec rspec --format RspecPrettyHtmlReporter " \
       "--exclude-pattern \"spec/unit/**/*_spec.rb\" spec")
