task default: %w[lint test]

desc "Run test/ on PicoRuby and FemtoRuby"
task :test do
  sh RbConfig.ruby, "test/run.rb", "picoruby", "femtoruby"
end

namespace :test do
  %w[picoruby femtoruby].each do |vm|
    desc "Run test/ on #{vm == "picoruby" ? "PicoRuby (the mruby VM)" : "FemtoRuby (the mruby/c VM)"}"
    task vm do
      sh RbConfig.ruby, "test/run.rb", vm
    end
  end
end

desc "Check the code that CRuby runs with RuboCop's Lint"
task :lint do
  sh "bundle", "exec", "rubocop", "Gemfile", "Rakefile", "mrbgem.rake", "mrbgems/picobrick-bin/mrbgem.rake", "test/run.rb", "test/support", "test/build_config.rb", "test/femtoruby_build_config.rb"
end

desc "Remove vendor/: the sources and the VMs the tests fetched and built"
task :clean do
  rm_rf "vendor"
end
