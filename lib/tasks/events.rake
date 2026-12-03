# frozen_string_literal: true

namespace :events do
  desc "Sync events from external autodrome calendars. Optional SOURCE=nring,igora"
  task sync: :environment do
    sources = ENV["SOURCE"]&.split(",")&.map(&:strip)&.reject(&:blank?)
    results = EventSync::Runner.new(sources: sources).call

    results.each do |r|
      if r.error
        puts "#{r.source}: ERROR — #{r.error}"
      else
        u = r.upsert
        puts "#{r.source}: fetched=#{r.fetched} created=#{u.created} updated=#{u.updated} cancelled=#{u.cancelled} skipped=#{u.skipped}"
      end
    end

    failed = results.select(&:error)
    if failed.any?
      # Частичный успех не должен ронять systemd-юнит: ночная синхронизация
      # повторится завтра, а упавший источник попадёт в вывод и лог.
      # Полная авария (не сработал ни один источник) — сигнал для алерта.
      all_failed = failed.size == results.size
      if all_failed
        abort "All event sources failed"
      else
        ok = results.size - failed.size
        puts "WARNING: #{failed.size} source(s) failed (#{failed.map(&:source).join(', ')}), #{ok} succeeded — retry tomorrow"
      end
    end
  end
end
