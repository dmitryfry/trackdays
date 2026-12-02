namespace :servers do
  desc "Poll sim server statuses from AC Server Manager HTTP API"
  task poll: :environment do
    AcServerStatusPoller.poll_all!
    counts = SimServer.group(:status).count
    puts "Sim server statuses: #{counts.map { |s, c| "#{s}=#{c}" }.join(', ')}"
  end
end
