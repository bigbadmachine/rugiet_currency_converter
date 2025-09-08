class Api::V1::ConversionsController < ApplicationController
  before_action :set_conversion_service

  def create
    begin
      result = @conversion_service.convert_currency(
        conversion_params[:amount],
        conversion_params[:source_currency],
        conversion_params[:target_currency]
      )

      render json: {
        success: true,
        data: {
          conversion: {
            id: result[:conversion].id,
            amount: result[:conversion].amount,
            source_currency: result[:conversion].source_currency,
            target_currency: result[:conversion].target_currency,
            converted_amount: result[:conversion].converted_amount,
            created_at: result[:conversion].created_at
          },
          exchange_rate: {
            rate: result[:rate_used],
            fetched_at: result[:rate_fetched_at]
          }
        }
      }, status: :created
    rescue ArgumentError => e
      render json: {
        success: false,
        error: e.message
      }, status: :bad_request
    rescue StandardError => e
      render json: {
        success: false,
        error: "Conversion failed: #{e.message}"
      }, status: :unprocessable_entity
    end
  end

  def index
    begin
      conversions = @conversion_service.get_conversion_history(conversion_params[:limit] || 10)

      render json: {
        success: true,
        data: conversions.map do |conversion|
          {
            id: conversion.id,
            amount: conversion.amount,
            source_currency: conversion.source_currency,
            target_currency: conversion.target_currency,
            converted_amount: conversion.converted_amount,
            exchange_rate: conversion.exchange_rate.rate,
            rate_fetched_at: conversion.exchange_rate.fetched_at,
            created_at: conversion.created_at
          }
        end
      }
    rescue StandardError => e
      render json: {
        success: false,
        error: "Failed to fetch conversion history: #{e.message}"
      }, status: :unprocessable_entity
    end
  end

  def currencies
    begin
      currencies = @conversion_service.get_available_currencies

      render json: {
        success: true,
        data: currencies
      }
    rescue StandardError => e
      render json: {
        success: false,
        error: "Failed to fetch available currencies: #{e.message}"
      }, status: :unprocessable_entity
    end
  end

  private

  def set_conversion_service
    @conversion_service = ConversionService.new
  end

  def conversion_params
    params.permit(:amount, :source_currency, :target_currency, :limit)
  end
end
