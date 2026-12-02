# frozen_string_literal: true

require_relative 'spec_helper'
require 'tmpdir'

RSpec.describe Helpers do
  describe '.theme' do
    it 'defaults to yeti when no theme is given' do
      expect(described_class.theme(nil)).to eq('yeti')
    end

    it 'accepts a supported theme regardless of case' do
      expect(described_class.theme('Cerulean')).to eq('cerulean')
    end

    it 'falls back to yeti for an unsupported theme' do
      expect(described_class.theme('not-a-theme')).to eq('yeti')
    end
  end

  describe '.rename_duplicate_filename' do
    around do |example|
      Dir.mktmpdir { |dir| @dir = dir; example.run }
    end

    def path(name)
      File.join(@dir, name)
    end

    it 'leaves a filename that does not exist alone' do
      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group.html'))
    end

    it 'appends a number to a duplicate, keeping the extension' do
      FileUtils.touch(path('group.html'))

      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group-2.html'))
    end

    it 'numbers past the duplicates that already exist' do
      FileUtils.touch(path('group.html'))
      FileUtils.touch(path('group-2.html'))

      expect(described_class.rename_duplicate_filename(path('group.html'))).to eq(path('group-3.html'))
    end
  end

  describe '.validate_report_path!' do
    around do |example|
      Dir.mktmpdir { |dir| @dir = dir; example.run }
    end

    it 'returns the expanded path for a report directory' do
      expect(described_class.validate_report_path!('tmp/reports')).to eq(File.join(Dir.pwd, 'tmp/reports'))
    end

    it 'refuses an empty path' do
      expect { described_class.validate_report_path!('') }.to raise_error(ArgumentError, /empty/)
      expect { described_class.validate_report_path!('   ') }.to raise_error(ArgumentError, /empty/)
      expect { described_class.validate_report_path!(nil) }.to raise_error(ArgumentError, /empty/)
    end

    it 'refuses the filesystem root' do
      expect { described_class.validate_report_path!('/') }.to raise_error(ArgumentError, /filesystem root/)
    end

    it 'refuses the home directory, however it is written' do
      expect { described_class.validate_report_path!(Dir.home) }.to raise_error(ArgumentError, /home directory/)
      expect { described_class.validate_report_path!('~') }.to raise_error(ArgumentError, /home directory/)
    end

    it 'refuses a symlink to the home directory' do
      link = File.join(@dir, 'reports')
      File.symlink(Dir.home, link)

      expect { described_class.validate_report_path!(link) }.to raise_error(ArgumentError, /home directory/)
    end

    it 'refuses the working directory' do
      expect { described_class.validate_report_path!('.') }.to raise_error(ArgumentError, /working directory/)
    end

    it 'refuses a directory that contains the working directory' do
      project = File.join(File.realpath(@dir), 'project')
      allow(Dir).to receive(:pwd).and_return(project)

      expect { described_class.validate_report_path!(@dir) }.to raise_error(ArgumentError, /contains the working directory/)
    end
  end
end
