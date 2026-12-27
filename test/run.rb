# Runs test/ on each of the VMs named, side by side: ruby test/run.rb picoruby femtoruby
require_relative "support/vm_build"

ROOT = File.realpath("..", __dir__)
VENDOR = File.join(ROOT, "vendor")
PICORUBY = ["https://github.com/picoruby/picoruby.git", "09dbb9d040f47916896aae265a44b62241381e14", %w[
  mrbgems/mruby-bin-mrbc mrbgems/mruby-compiler mrbgems/picoruby-machine/lib/estalloc
  mrbgems/picoruby-mruby/lib/mruby mrbgems/picoruby-mrubyc/lib/mrubyc
]].freeze # 4.1.0
PICOTEST_PARALLEL = ["https://github.com/minishibakobo/picoruby-picotest-parallel.git", "78906f9824e2af95832fbb9ae1cc70794f3f5f78"].freeze
VMS = {
  "picoruby" => { target: "picobrick-test", config: "test/build_config.rb", command: "picobrick",
                  gems: { "picoruby-picobrick" => ROOT, "picobrick-bin" => File.join(ROOT, "mrbgems/picobrick-bin") } },
  "femtoruby" => { target: "picobrick-femtoruby-test", config: "test/femtoruby_build_config.rb", gems: { "picoruby-picobrick" => ROOT } }
}.freeze

# The entry program of picobrick-bin: the arguments reach Picobrick::CLI, and what it returns is the exit status
def command_runs?(command)
  version = IO.popen([command, "-v"], &:read)
  runs = version.match?(/\Apicobrick \d/) && $?.success? && system(command, "-x", err: File::NULL) == false && $?.exitstatus == 1
  puts "picobrick -v, -x: #{runs ? "ok" : "failed"}"
  runs
end

unknown = ARGV - VMS.keys
abort "usage: ruby test/run.rb #{VMS.keys.join(" ")}" if ARGV.empty? || !unknown.empty?

source = Checkout.fetch(VENDOR, *PICORUBY)
libraries = [File.join(source, "mrbgems/picoruby-picotest/mrblib"), File.join(Checkout.fetch(VENDOR, *PICOTEST_PARALLEL), "mrblib")]
results = ARGV.map do |name|
  Thread.new do
    settings = VMS.fetch(name)
    vm = VMBuild.new(source: source, target: settings[:target], config: File.join(ROOT, settings[:config]), gems: settings[:gems])
    built = vm.build(vm.bin(name), *settings[:command]&.then { |command| vm.bin(command) })
    output, passed = vm.picotest(name, File.join(ROOT, "test"), libraries, require_name: "picobrick")
    puts "#{name}: #{built ? "built" : "the build is up to date"}\n#{output}"
    passed && (settings[:command].nil? || command_runs?(vm.bin(settings[:command])))
  rescue RuntimeError => e
    puts "#{name}: #{e.message}"
    false
  end
end
exit results.map(&:value).all?
