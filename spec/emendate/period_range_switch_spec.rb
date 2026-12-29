# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Period date range switches" do
  [
    ["1990s", "1989-12-31", "1990s", "2000-01-01", true],
    ["mid 20th century", "1933-12-31", "mid 20th century", "1968-01-01", true],
    ["2uuu", "1999-12-31", "1uuu", "2000-01-01", true],
    ["summer 2020", "2020-06-30", "summer 2020", "2020-10-01", false]
  ].each do |period, before_end, after_period, after_start, unmodified_range|
    context "with #{period}" do
      it "treats before as a single point by default" do
        result = Emendate.parse("before #{period}")
        expect(result.errors).to be_empty
        expect(result.date_count).to eq(1)
        date = result.dates.first
        expect(date.date_start_full).to eq(before_end)
        expect(date.date_end_full).to eq(before_end)
        expect(date.inclusive_range).to be(false)
        expect(date.range_switch).to eq(:before)
      end

      it "preserves before as a range when configured" do
        result = Emendate.parse("before #{period}",
          before_date_treatment: :range)
        expect(result.errors).to be_empty
        expect(result.date_count).to eq(1)
        date = result.dates.first
        expect(date.date_start_full).to eq("1583-01-01")
        expect(date.date_end_full).to eq(before_end)
        expect(date.inclusive_range).to be(true)
      end

      it "preserves the range classification without a modifier" do
        result = Emendate.parse(period)
        expect(result.errors).to be_empty
        expect(result.date_count).to eq(1)
        expect(result.dates.first.inclusive_range).to be(unmodified_range)
      end

      it "preserves after as a range" do
        result = Emendate.parse("after #{after_period}")
        expect(result.errors).to be_empty
        expect(result.date_count).to eq(1)
        date = result.dates.first
        expect(date.date_start_full).to eq(after_start)
        expect(date.date_end_full).to eq(Date.today.iso8601)
        expect(date.inclusive_range).to be(true)
        expect(date.range_switch).to eq(:after)
      end
    end
  end
end
