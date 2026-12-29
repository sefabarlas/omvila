import 'package:omvila_api/src/model/account_deletion_confirm.dart';
import 'package:omvila_api/src/model/admin_app_version_impact.dart';
import 'package:omvila_api/src/model/admin_app_version_policy.dart';
import 'package:omvila_api/src/model/admin_app_version_policy_list.dart';
import 'package:omvila_api/src/model/admin_app_version_policy_update.dart';
import 'package:omvila_api/src/model/admin_approval_queue.dart';
import 'package:omvila_api/src/model/admin_approval_queue_item.dart';
import 'package:omvila_api/src/model/admin_approval_queue_item_payment_notice.dart';
import 'package:omvila_api/src/model/admin_approval_queue_item_payment_notice_candidate.dart';
import 'package:omvila_api/src/model/admin_approval_queue_item_sms_sender.dart';
import 'package:omvila_api/src/model/admin_attention_brand.dart';
import 'package:omvila_api/src/model/admin_auth_result.dart';
import 'package:omvila_api/src/model/admin_brand_attention.dart';
import 'package:omvila_api/src/model/admin_brand_closure_rejection.dart';
import 'package:omvila_api/src/model/admin_brand_closure_summary.dart';
import 'package:omvila_api/src/model/admin_brand_detail.dart';
import 'package:omvila_api/src/model/admin_brand_detail_appointments_this_month.dart';
import 'package:omvila_api/src/model/admin_brand_detail_credits.dart';
import 'package:omvila_api/src/model/admin_brand_detail_owner.dart';
import 'package:omvila_api/src/model/admin_brand_detail_subscription.dart';
import 'package:omvila_api/src/model/admin_brand_device.dart';
import 'package:omvila_api/src/model/admin_brand_feature_usage.dart';
import 'package:omvila_api/src/model/admin_brand_last_sign_in.dart';
import 'package:omvila_api/src/model/admin_brand_list_item.dart';
import 'package:omvila_api/src/model/admin_brand_onboarding.dart';
import 'package:omvila_api/src/model/admin_brand_page.dart';
import 'package:omvila_api/src/model/admin_brand_page_counts.dart';
import 'package:omvila_api/src/model/admin_brand_ref.dart';
import 'package:omvila_api/src/model/admin_brand_session.dart';
import 'package:omvila_api/src/model/admin_brand_session_page.dart';
import 'package:omvila_api/src/model/admin_brand_status_change.dart';
import 'package:omvila_api/src/model/admin_brand_suspension.dart';
import 'package:omvila_api/src/model/admin_brand_suspension_impact.dart';
import 'package:omvila_api/src/model/admin_brand_timeline.dart';
import 'package:omvila_api/src/model/admin_brand_usage.dart';
import 'package:omvila_api/src/model/admin_brand_usage_undelivered_messages.dart';
import 'package:omvila_api/src/model/admin_brand_usage_week.dart';
import 'package:omvila_api/src/model/admin_credit_grant.dart';
import 'package:omvila_api/src/model/admin_credit_grant_result.dart';
import 'package:omvila_api/src/model/admin_credit_package.dart';
import 'package:omvila_api/src/model/admin_credit_package_catalog.dart';
import 'package:omvila_api/src/model/admin_credit_package_catalog_update.dart';
import 'package:omvila_api/src/model/admin_credit_transaction.dart';
import 'package:omvila_api/src/model/admin_credit_transaction_page.dart';
import 'package:omvila_api/src/model/admin_otp_request.dart';
import 'package:omvila_api/src/model/admin_overview.dart';
import 'package:omvila_api/src/model/admin_overview_active_brands.dart';
import 'package:omvila_api/src/model/admin_overview_funnel.dart';
import 'package:omvila_api/src/model/admin_overview_past_due.dart';
import 'package:omvila_api/src/model/admin_overview_pending_approvals.dart';
import 'package:omvila_api/src/model/admin_overview_trialing.dart';
import 'package:omvila_api/src/model/admin_payment_notice_detail.dart';
import 'package:omvila_api/src/model/admin_payment_notice_detail_candidate_window.dart';
import 'package:omvila_api/src/model/admin_payment_notice_detail_receipt.dart';
import 'package:omvila_api/src/model/admin_payment_notice_detail_resolution.dart';
import 'package:omvila_api/src/model/admin_payment_notice_match.dart';
import 'package:omvila_api/src/model/admin_payment_notice_page.dart';
import 'package:omvila_api/src/model/admin_payment_notice_resolution.dart';
import 'package:omvila_api/src/model/admin_plan.dart';
import 'package:omvila_api/src/model/admin_plan_catalog.dart';
import 'package:omvila_api/src/model/admin_plan_catalog_rules.dart';
import 'package:omvila_api/src/model/admin_plan_catalog_update.dart';
import 'package:omvila_api/src/model/admin_plan_change.dart';
import 'package:omvila_api/src/model/admin_plan_update.dart';
import 'package:omvila_api/src/model/admin_refresh_request.dart';
import 'package:omvila_api/src/model/admin_session.dart';
import 'package:omvila_api/src/model/admin_session_user.dart';
import 'package:omvila_api/src/model/admin_sms_sender_decision.dart';
import 'package:omvila_api/src/model/admin_sms_sender_rejection.dart';
import 'package:omvila_api/src/model/admin_subscription_list_item.dart';
import 'package:omvila_api/src/model/admin_subscription_list_item_next_step.dart';
import 'package:omvila_api/src/model/admin_subscription_page.dart';
import 'package:omvila_api/src/model/admin_subscription_page_counts.dart';
import 'package:omvila_api/src/model/admin_trial_campaign.dart';
import 'package:omvila_api/src/model/admin_trial_campaign_input.dart';
import 'package:omvila_api/src/model/admin_trial_campaign_list.dart';
import 'package:omvila_api/src/model/admin_undelivered_message_group.dart';
import 'package:omvila_api/src/model/app_version_policy.dart';
import 'package:omvila_api/src/model/appointment_created.dart';
import 'package:omvila_api/src/model/appointment_detail.dart';
import 'package:omvila_api/src/model/appointment_detail_cancellation.dart';
import 'package:omvila_api/src/model/appointment_detail_customer.dart';
import 'package:omvila_api/src/model/appointment_history_entry.dart';
import 'package:omvila_api/src/model/appointment_item_request.dart';
import 'package:omvila_api/src/model/appointment_item_view.dart';
import 'package:omvila_api/src/model/audit_log_entry.dart';
import 'package:omvila_api/src/model/audit_log_entry_actor.dart';
import 'package:omvila_api/src/model/audit_log_page.dart';
import 'package:omvila_api/src/model/bank_account.dart';
import 'package:omvila_api/src/model/bank_account_write.dart';
import 'package:omvila_api/src/model/bank_transaction.dart';
import 'package:omvila_api/src/model/bank_transaction_candidate.dart';
import 'package:omvila_api/src/model/bank_transaction_create.dart';
import 'package:omvila_api/src/model/bank_transaction_import_result.dart';
import 'package:omvila_api/src/model/bank_transaction_import_result_errors_inner.dart';
import 'package:omvila_api/src/model/bank_transaction_page.dart';
import 'package:omvila_api/src/model/booking_page_settings.dart';
import 'package:omvila_api/src/model/booking_page_settings_update.dart';
import 'package:omvila_api/src/model/booking_token_result.dart';
import 'package:omvila_api/src/model/branch.dart';
import 'package:omvila_api/src/model/branch_create.dart';
import 'package:omvila_api/src/model/branch_ref.dart';
import 'package:omvila_api/src/model/branch_service_price.dart';
import 'package:omvila_api/src/model/branch_update.dart';
import 'package:omvila_api/src/model/brand.dart';
import 'package:omvila_api/src/model/brand_closure_request.dart';
import 'package:omvila_api/src/model/brand_closure_terms.dart';
import 'package:omvila_api/src/model/brand_gallery_order.dart';
import 'package:omvila_api/src/model/brand_settings.dart';
import 'package:omvila_api/src/model/brand_update.dart';
import 'package:omvila_api/src/model/calendar_appointment.dart';
import 'package:omvila_api/src/model/calendar_view.dart';
import 'package:omvila_api/src/model/calendar_view_days_inner.dart';
import 'package:omvila_api/src/model/calendar_view_days_inner_staff_hours_inner.dart';
import 'package:omvila_api/src/model/calendar_view_staff_inner.dart';
import 'package:omvila_api/src/model/cash_day.dart';
import 'package:omvila_api/src/model/cash_day_close_request.dart';
import 'package:omvila_api/src/model/cash_day_closing.dart';
import 'package:omvila_api/src/model/cash_day_transfer.dart';
import 'package:omvila_api/src/model/cash_method_total.dart';
import 'package:omvila_api/src/model/commission_day_amount.dart';
import 'package:omvila_api/src/model/commission_report.dart';
import 'package:omvila_api/src/model/commission_report_row.dart';
import 'package:omvila_api/src/model/commission_week_day.dart';
import 'package:omvila_api/src/model/completion_payment.dart';
import 'package:omvila_api/src/model/credit_package.dart';
import 'package:omvila_api/src/model/credit_package_list.dart';
import 'package:omvila_api/src/model/credit_purchase_instructions.dart';
import 'package:omvila_api/src/model/credit_purchase_request.dart';
import 'package:omvila_api/src/model/customer_appointment_row.dart';
import 'package:omvila_api/src/model/customer_appointment_row_item.dart';
import 'package:omvila_api/src/model/customer_cancel_request.dart';
import 'package:omvila_api/src/model/customer_create.dart';
import 'package:omvila_api/src/model/customer_deletion_preview.dart';
import 'package:omvila_api/src/model/customer_deletion_preview_active_packages_inner.dart';
import 'package:omvila_api/src/model/customer_deletion_request.dart';
import 'package:omvila_api/src/model/customer_import_commit_request.dart';
import 'package:omvila_api/src/model/customer_import_preview.dart';
import 'package:omvila_api/src/model/customer_import_result.dart';
import 'package:omvila_api/src/model/customer_import_row_error.dart';
import 'package:omvila_api/src/model/customer_last_notification.dart';
import 'package:omvila_api/src/model/customer_loyalty_card.dart';
import 'package:omvila_api/src/model/customer_loyalty_card_program.dart';
import 'package:omvila_api/src/model/customer_loyalty_reward.dart';
import 'package:omvila_api/src/model/customer_merge_request.dart';
import 'package:omvila_api/src/model/customer_package.dart';
import 'package:omvila_api/src/model/customer_package_item_view.dart';
import 'package:omvila_api/src/model/customer_package_page.dart';
import 'package:omvila_api/src/model/customer_payment_page.dart';
import 'package:omvila_api/src/model/customer_ref.dart';
import 'package:omvila_api/src/model/customer_review_page.dart';
import 'package:omvila_api/src/model/customer_sms_options.dart';
import 'package:omvila_api/src/model/customer_sms_send_request.dart';
import 'package:omvila_api/src/model/customer_sms_send_result.dart';
import 'package:omvila_api/src/model/customer_sms_template_option.dart';
import 'package:omvila_api/src/model/customer_summary.dart';
import 'package:omvila_api/src/model/data_deletion_request_page.dart';
import 'package:omvila_api/src/model/data_deletion_request_view.dart';
import 'package:omvila_api/src/model/data_export_request.dart';
import 'package:omvila_api/src/model/data_export_request_result.dart';
import 'package:omvila_api/src/model/day_search_request.dart';
import 'package:omvila_api/src/model/day_search_result.dart';
import 'package:omvila_api/src/model/day_search_result_days_inner.dart';
import 'package:omvila_api/src/model/deposit_instructions.dart';
import 'package:omvila_api/src/model/deposit_refund_request.dart';
import 'package:omvila_api/src/model/deposit_rule.dart';
import 'package:omvila_api/src/model/deposit_view.dart';
import 'package:omvila_api/src/model/device_registration.dart';
import 'package:omvila_api/src/model/gallery_photo.dart';
import 'package:omvila_api/src/model/gift_voucher_cancel_request.dart';
import 'package:omvila_api/src/model/gift_voucher_detail.dart';
import 'package:omvila_api/src/model/gift_voucher_list_summary.dart';
import 'package:omvila_api/src/model/gift_voucher_page.dart';
import 'package:omvila_api/src/model/gift_voucher_redemption_request.dart';
import 'package:omvila_api/src/model/gift_voucher_redemption_view.dart';
import 'package:omvila_api/src/model/gift_voucher_sale_request.dart';
import 'package:omvila_api/src/model/gift_voucher_summary.dart';
import 'package:omvila_api/src/model/google_calendar_callback_request.dart';
import 'package:omvila_api/src/model/google_calendar_connect_url.dart';
import 'package:omvila_api/src/model/google_calendar_connection.dart';
import 'package:omvila_api/src/model/in_app_notification.dart';
import 'package:omvila_api/src/model/in_app_notification_page.dart';
import 'package:omvila_api/src/model/loyalty_adjustment_request.dart';
import 'package:omvila_api/src/model/loyalty_card_progress.dart';
import 'package:omvila_api/src/model/loyalty_program.dart';
import 'package:omvila_api/src/model/loyalty_program_reward_service.dart';
import 'package:omvila_api/src/model/loyalty_program_update.dart';
import 'package:omvila_api/src/model/loyalty_reward_redemption_request.dart';
import 'package:omvila_api/src/model/loyalty_reward_summary.dart';
import 'package:omvila_api/src/model/manage_account_deletion_result.dart';
import 'package:omvila_api/src/model/manage_appointment_create.dart';
import 'package:omvila_api/src/model/manage_appointment_create_deposit.dart';
import 'package:omvila_api/src/model/manage_appointment_create_items_inner.dart';
import 'package:omvila_api/src/model/manage_appointment_create_new_customer.dart';
import 'package:omvila_api/src/model/manage_approve_request.dart';
import 'package:omvila_api/src/model/manage_auth_result.dart';
import 'package:omvila_api/src/model/manage_cancel_request.dart';
import 'package:omvila_api/src/model/manage_complete_request.dart';
import 'package:omvila_api/src/model/manage_create_services_from_templates201_response.dart';
import 'package:omvila_api/src/model/manage_create_services_from_templates_request.dart';
import 'package:omvila_api/src/model/manage_create_services_from_templates_request_items_inner.dart';
import 'package:omvila_api/src/model/manage_list_branch_overrides200_response.dart';
import 'package:omvila_api/src/model/manage_list_branches200_response.dart';
import 'package:omvila_api/src/model/manage_list_customer_appointments200_response.dart';
import 'package:omvila_api/src/model/manage_list_customers200_response.dart';
import 'package:omvila_api/src/model/manage_list_rebook_due_customers200_response.dart';
import 'package:omvila_api/src/model/manage_list_service_categories200_response.dart';
import 'package:omvila_api/src/model/manage_list_service_templates200_response.dart';
import 'package:omvila_api/src/model/manage_list_staff200_response.dart';
import 'package:omvila_api/src/model/manage_list_time_off200_response.dart';
import 'package:omvila_api/src/model/manage_otp_request.dart';
import 'package:omvila_api/src/model/manage_overview.dart';
import 'package:omvila_api/src/model/manage_overview_pending_approval.dart';
import 'package:omvila_api/src/model/manage_overview_walk_ins.dart';
import 'package:omvila_api/src/model/manage_overview_weekly_occupancy.dart';
import 'package:omvila_api/src/model/manage_overview_weekly_occupancy_staff_inner.dart';
import 'package:omvila_api/src/model/manage_record_onboarding_event_request.dart';
import 'package:omvila_api/src/model/manage_reschedule_request.dart';
import 'package:omvila_api/src/model/manage_reschedule_request_items_inner.dart';
import 'package:omvila_api/src/model/manage_session.dart';
import 'package:omvila_api/src/model/manage_session_brand.dart';
import 'package:omvila_api/src/model/manage_session_membership.dart';
import 'package:omvila_api/src/model/manage_session_sms_credits.dart';
import 'package:omvila_api/src/model/manage_session_user.dart';
import 'package:omvila_api/src/model/manage_set_staff_services_request.dart';
import 'package:omvila_api/src/model/manage_suspension.dart';
import 'package:omvila_api/src/model/manage_today.dart';
import 'package:omvila_api/src/model/manage_user.dart';
import 'package:omvila_api/src/model/manage_user_list.dart';
import 'package:omvila_api/src/model/manage_user_update.dart';
import 'package:omvila_api/src/model/manage_waitlist_create.dart';
import 'package:omvila_api/src/model/mark_notifications_read_request.dart';
import 'package:omvila_api/src/model/me_account_deletion_confirm.dart';
import 'package:omvila_api/src/model/me_account_deletion_result.dart';
import 'package:omvila_api/src/model/me_appointment.dart';
import 'package:omvila_api/src/model/me_appointment_branch.dart';
import 'package:omvila_api/src/model/me_appointment_deposit.dart';
import 'package:omvila_api/src/model/me_appointment_item.dart';
import 'package:omvila_api/src/model/me_appointment_page.dart';
import 'package:omvila_api/src/model/me_appointment_review.dart';
import 'package:omvila_api/src/model/me_appointment_summary.dart';
import 'package:omvila_api/src/model/me_auth_result.dart';
import 'package:omvila_api/src/model/me_branch_ref.dart';
import 'package:omvila_api/src/model/me_brand.dart';
import 'package:omvila_api/src/model/me_brand_list.dart';
import 'package:omvila_api/src/model/me_brand_package_badge.dart';
import 'package:omvila_api/src/model/me_brand_ref.dart';
import 'package:omvila_api/src/model/me_consent.dart';
import 'package:omvila_api/src/model/me_consent_list.dart';
import 'package:omvila_api/src/model/me_logout_request.dart';
import 'package:omvila_api/src/model/me_loyalty_card.dart';
import 'package:omvila_api/src/model/me_marketing_consent_update.dart';
import 'package:omvila_api/src/model/me_message_channel_update.dart';
import 'package:omvila_api/src/model/me_notification.dart';
import 'package:omvila_api/src/model/me_notification_page.dart';
import 'package:omvila_api/src/model/me_notification_target.dart';
import 'package:omvila_api/src/model/me_otp_request.dart';
import 'package:omvila_api/src/model/me_package.dart';
import 'package:omvila_api/src/model/me_package_list.dart';
import 'package:omvila_api/src/model/me_payment_page.dart';
import 'package:omvila_api/src/model/me_payment_row.dart';
import 'package:omvila_api/src/model/me_profile.dart';
import 'package:omvila_api/src/model/me_profile_update.dart';
import 'package:omvila_api/src/model/me_refresh_request.dart';
import 'package:omvila_api/src/model/me_reschedule_request.dart';
import 'package:omvila_api/src/model/me_reschedule_slot_search.dart';
import 'package:omvila_api/src/model/me_review.dart';
import 'package:omvila_api/src/model/me_review_create.dart';
import 'package:omvila_api/src/model/me_save_brand_request.dart';
import 'package:omvila_api/src/model/message_channels.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/my_commission_entry.dart';
import 'package:omvila_api/src/model/my_commission_summary.dart';
import 'package:omvila_api/src/model/my_commission_summary_next_accrual.dart';
import 'package:omvila_api/src/model/my_notification_preferences.dart';
import 'package:omvila_api/src/model/my_profile.dart';
import 'package:omvila_api/src/model/my_profile_update.dart';
import 'package:omvila_api/src/model/notification_settings.dart';
import 'package:omvila_api/src/model/notification_settings_update.dart';
import 'package:omvila_api/src/model/notification_settings_update_templates_inner.dart';
import 'package:omvila_api/src/model/notification_target.dart';
import 'package:omvila_api/src/model/notification_template_setting.dart';
import 'package:omvila_api/src/model/omvila_bank_account.dart';
import 'package:omvila_api/src/model/onboarding_checklist.dart';
import 'package:omvila_api/src/model/onboarding_checklist_steps_inner.dart';
import 'package:omvila_api/src/model/otp_challenge_response.dart';
import 'package:omvila_api/src/model/otp_verify_request.dart';
import 'package:omvila_api/src/model/overview_no_show.dart';
import 'package:omvila_api/src/model/package_definition.dart';
import 'package:omvila_api/src/model/package_definition_items_inner.dart';
import 'package:omvila_api/src/model/package_item_write.dart';
import 'package:omvila_api/src/model/package_list.dart';
import 'package:omvila_api/src/model/package_overview.dart';
import 'package:omvila_api/src/model/package_redemption_request.dart';
import 'package:omvila_api/src/model/package_refund_request.dart';
import 'package:omvila_api/src/model/package_sale_request.dart';
import 'package:omvila_api/src/model/package_session_usage_view.dart';
import 'package:omvila_api/src/model/package_transfer_request.dart';
import 'package:omvila_api/src/model/package_write.dart';
import 'package:omvila_api/src/model/payment_notice_summary.dart';
import 'package:omvila_api/src/model/payment_view.dart';
import 'package:omvila_api/src/model/pending_approval_item.dart';
import 'package:omvila_api/src/model/pending_approval_list.dart';
import 'package:omvila_api/src/model/phone_reveal_request.dart';
import 'package:omvila_api/src/model/plan_features.dart';
import 'package:omvila_api/src/model/plan_ref.dart';
import 'package:omvila_api/src/model/privacy_settings.dart';
import 'package:omvila_api/src/model/privacy_settings_standard_notice.dart';
import 'package:omvila_api/src/model/privacy_settings_update.dart';
import 'package:omvila_api/src/model/problem.dart';
import 'package:omvila_api/src/model/product_create_request.dart';
import 'package:omvila_api/src/model/product_detail.dart';
import 'package:omvila_api/src/model/product_initial_stock.dart';
import 'package:omvila_api/src/model/product_line_request.dart';
import 'package:omvila_api/src/model/product_list_summary.dart';
import 'package:omvila_api/src/model/product_page.dart';
import 'package:omvila_api/src/model/product_return_line_request.dart';
import 'package:omvila_api/src/model/product_return_line_view.dart';
import 'package:omvila_api/src/model/product_return_request.dart';
import 'package:omvila_api/src/model/product_return_view.dart';
import 'package:omvila_api/src/model/product_sale_detail.dart';
import 'package:omvila_api/src/model/product_sale_line_view.dart';
import 'package:omvila_api/src/model/product_sale_request.dart';
import 'package:omvila_api/src/model/product_stock_movement_view.dart';
import 'package:omvila_api/src/model/product_summary.dart';
import 'package:omvila_api/src/model/product_update_request.dart';
import 'package:omvila_api/src/model/public_appointment.dart';
import 'package:omvila_api/src/model/public_appointment_branch.dart';
import 'package:omvila_api/src/model/public_appointment_brand.dart';
import 'package:omvila_api/src/model/public_appointment_cancellation.dart';
import 'package:omvila_api/src/model/public_appointment_create.dart';
import 'package:omvila_api/src/model/public_appointment_create_use_package_items_inner.dart';
import 'package:omvila_api/src/model/public_appointment_deposit.dart';
import 'package:omvila_api/src/model/public_appointment_items_inner.dart';
import 'package:omvila_api/src/model/public_brand.dart';
import 'package:omvila_api/src/model/public_brand_branches_inner.dart';
import 'package:omvila_api/src/model/public_brand_rating.dart';
import 'package:omvila_api/src/model/public_catalog.dart';
import 'package:omvila_api/src/model/public_catalog_categories_inner.dart';
import 'package:omvila_api/src/model/public_catalog_services_inner.dart';
import 'package:omvila_api/src/model/public_catalog_staff_inner.dart';
import 'package:omvila_api/src/model/public_catalog_staff_inner_surcharges_inner.dart';
import 'package:omvila_api/src/model/public_launch_notification_create.dart';
import 'package:omvila_api/src/model/public_list_my_packages200_response.dart';
import 'package:omvila_api/src/model/public_otp_request.dart';
import 'package:omvila_api/src/model/public_otp_request_result.dart';
import 'package:omvila_api/src/model/public_privacy_notice.dart';
import 'package:omvila_api/src/model/public_reschedule_appointment_request.dart';
import 'package:omvila_api/src/model/public_review_create.dart';
import 'package:omvila_api/src/model/public_review_invite.dart';
import 'package:omvila_api/src/model/public_review_invite_brand.dart';
import 'package:omvila_api/src/model/public_review_invite_review.dart';
import 'package:omvila_api/src/model/public_review_invite_staff.dart';
import 'package:omvila_api/src/model/public_search_reschedule_slots_request.dart';
import 'package:omvila_api/src/model/public_trial_campaign.dart';
import 'package:omvila_api/src/model/public_trial_offer.dart';
import 'package:omvila_api/src/model/public_waitlist_entry.dart';
import 'package:omvila_api/src/model/public_waitlist_join.dart';
import 'package:omvila_api/src/model/public_waitlist_offer.dart';
import 'package:omvila_api/src/model/public_waitlist_offer_branch.dart';
import 'package:omvila_api/src/model/public_waitlist_offer_brand.dart';
import 'package:omvila_api/src/model/public_waitlist_offer_items_inner.dart';
import 'package:omvila_api/src/model/rebook_due_customer.dart';
import 'package:omvila_api/src/model/recurrence_request.dart';
import 'package:omvila_api/src/model/refresh_request.dart';
import 'package:omvila_api/src/model/registered_device.dart';
import 'package:omvila_api/src/model/report_overview.dart';
import 'package:omvila_api/src/model/report_overview_daily_collections_inner.dart';
import 'package:omvila_api/src/model/report_overview_no_show.dart';
import 'package:omvila_api/src/model/report_overview_online.dart';
import 'package:omvila_api/src/model/revealed_phone.dart';
import 'package:omvila_api/src/model/review_overview.dart';
import 'package:omvila_api/src/model/review_overview_top_staff.dart';
import 'package:omvila_api/src/model/review_page.dart';
import 'package:omvila_api/src/model/review_reply_request.dart';
import 'package:omvila_api/src/model/review_view.dart';
import 'package:omvila_api/src/model/review_view_reply.dart';
import 'package:omvila_api/src/model/role_matrix.dart';
import 'package:omvila_api/src/model/role_matrix_rows_inner.dart';
import 'package:omvila_api/src/model/segment_view.dart';
import 'package:omvila_api/src/model/service.dart';
import 'package:omvila_api/src/model/service_category.dart';
import 'package:omvila_api/src/model/service_category_write.dart';
import 'package:omvila_api/src/model/service_stage.dart';
import 'package:omvila_api/src/model/service_template.dart';
import 'package:omvila_api/src/model/service_write.dart';
import 'package:omvila_api/src/model/signup_request.dart';
import 'package:omvila_api/src/model/slot.dart';
import 'package:omvila_api/src/model/slot_items_inner.dart';
import 'package:omvila_api/src/model/slot_search_request.dart';
import 'package:omvila_api/src/model/slot_search_result.dart';
import 'package:omvila_api/src/model/sms_overview.dart';
import 'package:omvila_api/src/model/sms_overview_sent_this_month.dart';
import 'package:omvila_api/src/model/sms_sender.dart';
import 'package:omvila_api/src/model/sms_sender_request.dart';
import 'package:omvila_api/src/model/staff_create.dart';
import 'package:omvila_api/src/model/staff_detail.dart';
import 'package:omvila_api/src/model/staff_detail_all_of_working_hours.dart';
import 'package:omvila_api/src/model/staff_permission_settings.dart';
import 'package:omvila_api/src/model/staff_permission_settings_update.dart';
import 'package:omvila_api/src/model/staff_service_assignment.dart';
import 'package:omvila_api/src/model/staff_summary.dart';
import 'package:omvila_api/src/model/staff_update.dart';
import 'package:omvila_api/src/model/stock_count_line_request.dart';
import 'package:omvila_api/src/model/stock_count_line_view.dart';
import 'package:omvila_api/src/model/stock_count_request.dart';
import 'package:omvila_api/src/model/stock_count_result.dart';
import 'package:omvila_api/src/model/stock_movement_request.dart';
import 'package:omvila_api/src/model/subscription_banner.dart';
import 'package:omvila_api/src/model/subscription_detail.dart';
import 'package:omvila_api/src/model/subscription_detail_branches.dart';
import 'package:omvila_api/src/model/subscription_detail_staff.dart';
import 'package:omvila_api/src/model/subscription_invoice.dart';
import 'package:omvila_api/src/model/subscription_invoice_page.dart';
import 'package:omvila_api/src/model/subscription_plan_list.dart';
import 'package:omvila_api/src/model/subscription_plan_option.dart';
import 'package:omvila_api/src/model/subscription_plan_selection.dart';
import 'package:omvila_api/src/model/time_interval.dart';
import 'package:omvila_api/src/model/time_off.dart';
import 'package:omvila_api/src/model/time_off_create.dart';
import 'package:omvila_api/src/model/time_off_created.dart';
import 'package:omvila_api/src/model/today_appointment.dart';
import 'package:omvila_api/src/model/today_commission.dart';
import 'package:omvila_api/src/model/today_walk_in_summary.dart';
import 'package:omvila_api/src/model/today_working_interval.dart';
import 'package:omvila_api/src/model/token_pair.dart';
import 'package:omvila_api/src/model/undelivered_message.dart';
import 'package:omvila_api/src/model/unread_notification_count.dart';
import 'package:omvila_api/src/model/usable_package_item.dart';
import 'package:omvila_api/src/model/waitlist_entry_view.dart';
import 'package:omvila_api/src/model/waitlist_list.dart';
import 'package:omvila_api/src/model/waitlist_offer_request.dart';
import 'package:omvila_api/src/model/waitlist_offer_view.dart';
import 'package:omvila_api/src/model/waitlist_overview.dart';
import 'package:omvila_api/src/model/waitlist_preferences.dart';
import 'package:omvila_api/src/model/walk_in_create.dart';
import 'package:omvila_api/src/model/walk_in_queue.dart';
import 'package:omvila_api/src/model/walk_in_start_request.dart';
import 'package:omvila_api/src/model/walk_in_started.dart';
import 'package:omvila_api/src/model/walk_in_ticket_view.dart';
import 'package:omvila_api/src/model/weekly_hours.dart';
import 'package:omvila_api/src/model/weekly_hours_days_inner.dart';
import 'package:omvila_api/src/model/working_hours_override.dart';
import 'package:omvila_api/src/model/working_hours_override_create.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'AccountDeletionConfirm':
          return AccountDeletionConfirm.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAppVersionImpact':
          return AdminAppVersionImpact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAppVersionPolicy':
          return AdminAppVersionPolicy.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAppVersionPolicyList':
          return AdminAppVersionPolicyList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAppVersionPolicyUpdate':
          return AdminAppVersionPolicyUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminApprovalQueue':
          return AdminApprovalQueue.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminApprovalQueueItem':
          return AdminApprovalQueueItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminApprovalQueueItemPaymentNotice':
          return AdminApprovalQueueItemPaymentNotice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminApprovalQueueItemPaymentNoticeCandidate':
          return AdminApprovalQueueItemPaymentNoticeCandidate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminApprovalQueueItemSmsSender':
          return AdminApprovalQueueItemSmsSender.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAttentionBrand':
          return AdminAttentionBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminAuthResult':
          return AdminAuthResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandAttention':
          return AdminBrandAttention.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandAttentionReason':
          
          
        case 'AdminBrandClosureRejection':
          return AdminBrandClosureRejection.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandClosureSummary':
          return AdminBrandClosureSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDetail':
          return AdminBrandDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDetailAppointmentsThisMonth':
          return AdminBrandDetailAppointmentsThisMonth.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDetailCredits':
          return AdminBrandDetailCredits.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDetailOwner':
          return AdminBrandDetailOwner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDetailSubscription':
          return AdminBrandDetailSubscription.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandDevice':
          return AdminBrandDevice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandFeature':
          
          
        case 'AdminBrandFeatureUsage':
          return AdminBrandFeatureUsage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandLastSignIn':
          return AdminBrandLastSignIn.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandListItem':
          return AdminBrandListItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandOnboarding':
          return AdminBrandOnboarding.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandPage':
          return AdminBrandPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandPageCounts':
          return AdminBrandPageCounts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandRef':
          return AdminBrandRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandSession':
          return AdminBrandSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandSessionPage':
          return AdminBrandSessionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandStatusChange':
          return AdminBrandStatusChange.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandSuspension':
          return AdminBrandSuspension.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandSuspensionImpact':
          return AdminBrandSuspensionImpact.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandTimeline':
          return AdminBrandTimeline.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandUsage':
          return AdminBrandUsage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandUsageUndeliveredMessages':
          return AdminBrandUsageUndeliveredMessages.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminBrandUsageWeek':
          return AdminBrandUsageWeek.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditGrant':
          return AdminCreditGrant.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditGrantResult':
          return AdminCreditGrantResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditPackage':
          return AdminCreditPackage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditPackageCatalog':
          return AdminCreditPackageCatalog.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditPackageCatalogUpdate':
          return AdminCreditPackageCatalogUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditTransaction':
          return AdminCreditTransaction.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminCreditTransactionPage':
          return AdminCreditTransactionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOtpRequest':
          return AdminOtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverview':
          return AdminOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverviewActiveBrands':
          return AdminOverviewActiveBrands.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverviewFunnel':
          return AdminOverviewFunnel.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverviewPastDue':
          return AdminOverviewPastDue.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverviewPendingApprovals':
          return AdminOverviewPendingApprovals.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminOverviewTrialing':
          return AdminOverviewTrialing.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeDetail':
          return AdminPaymentNoticeDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeDetailCandidateWindow':
          return AdminPaymentNoticeDetailCandidateWindow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeDetailReceipt':
          return AdminPaymentNoticeDetailReceipt.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeDetailResolution':
          return AdminPaymentNoticeDetailResolution.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeMatch':
          return AdminPaymentNoticeMatch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticePage':
          return AdminPaymentNoticePage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPaymentNoticeResolution':
          return AdminPaymentNoticeResolution.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPermission':
          
          
        case 'AdminPlan':
          return AdminPlan.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPlanCatalog':
          return AdminPlanCatalog.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPlanCatalogRules':
          return AdminPlanCatalogRules.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPlanCatalogUpdate':
          return AdminPlanCatalogUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPlanChange':
          return AdminPlanChange.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminPlanUpdate':
          return AdminPlanUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminRefreshRequest':
          return AdminRefreshRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSession':
          return AdminSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSessionUser':
          return AdminSessionUser.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSmsSenderDecision':
          return AdminSmsSenderDecision.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSmsSenderRejection':
          return AdminSmsSenderRejection.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSubscriptionListItem':
          return AdminSubscriptionListItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSubscriptionListItemNextStep':
          return AdminSubscriptionListItemNextStep.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSubscriptionPage':
          return AdminSubscriptionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminSubscriptionPageCounts':
          return AdminSubscriptionPageCounts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminTrialCampaign':
          return AdminTrialCampaign.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminTrialCampaignInput':
          return AdminTrialCampaignInput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminTrialCampaignList':
          return AdminTrialCampaignList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUndeliveredMessageGroup':
          return AdminUndeliveredMessageGroup.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AdminUndeliveredMessageReason':
          
          
        case 'AppVersionPolicy':
          return AppVersionPolicy.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentChannel':
          
          
        case 'AppointmentCreated':
          return AppointmentCreated.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDetail':
          return AppointmentDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDetailCancellation':
          return AppointmentDetailCancellation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDetailCustomer':
          return AppointmentDetailCustomer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentHistoryEntry':
          return AppointmentHistoryEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentItemRequest':
          return AppointmentItemRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentItemView':
          return AppointmentItemView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentStatus':
          
          
        case 'AuditLogEntry':
          return AuditLogEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuditLogEntryActor':
          return AuditLogEntryActor.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AuditLogPage':
          return AuditLogPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankAccount':
          return BankAccount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankAccountWrite':
          return BankAccountWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransaction':
          return BankTransaction.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransactionCandidate':
          return BankTransactionCandidate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransactionCreate':
          return BankTransactionCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransactionImportResult':
          return BankTransactionImportResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransactionImportResultErrorsInner':
          return BankTransactionImportResultErrorsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BankTransactionPage':
          return BankTransactionPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BillingCycle':
          
          
        case 'BookingPageSettings':
          return BookingPageSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BookingPageSettingsUpdate':
          return BookingPageSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BookingTokenResult':
          return BookingTokenResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Branch':
          return Branch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchCreate':
          return BranchCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchRef':
          return BranchRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchServicePrice':
          return BranchServicePrice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BranchUpdate':
          return BranchUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Brand':
          return Brand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BrandClosureRequest':
          return BrandClosureRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BrandClosureRequestStatus':
          
          
        case 'BrandClosureTerms':
          return BrandClosureTerms.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BrandGalleryOrder':
          return BrandGalleryOrder.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BrandSettings':
          return BrandSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BrandUpdate':
          return BrandUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CalendarAppointment':
          return CalendarAppointment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CalendarView':
          return CalendarView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CalendarViewDaysInner':
          return CalendarViewDaysInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CalendarViewDaysInnerStaffHoursInner':
          return CalendarViewDaysInnerStaffHoursInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CalendarViewStaffInner':
          return CalendarViewStaffInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CancellationReason':
          
          
        case 'CashDay':
          return CashDay.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashDayCloseRequest':
          return CashDayCloseRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashDayClosing':
          return CashDayClosing.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashDayTransfer':
          return CashDayTransfer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CashMethodTotal':
          return CashMethodTotal.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CollectedPaymentMethod':
          
          
        case 'CommissionDayAmount':
          return CommissionDayAmount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommissionEntryStatus':
          
          
        case 'CommissionEntryType':
          
          
        case 'CommissionReport':
          return CommissionReport.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommissionReportRow':
          return CommissionReportRow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CommissionWeekDay':
          return CommissionWeekDay.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CompletionPayment':
          return CompletionPayment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditPackage':
          return CreditPackage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditPackageList':
          return CreditPackageList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditPurchaseInstructions':
          return CreditPurchaseInstructions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditPurchaseRequest':
          return CreditPurchaseRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreditTransactionType':
          
          
        case 'CustomerAppointmentRow':
          return CustomerAppointmentRow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerAppointmentRowItem':
          return CustomerAppointmentRowItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerCancelRequest':
          return CustomerCancelRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerCreate':
          return CustomerCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerDeletionPreview':
          return CustomerDeletionPreview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerDeletionPreviewActivePackagesInner':
          return CustomerDeletionPreviewActivePackagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerDeletionRequest':
          return CustomerDeletionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerImportCommitRequest':
          return CustomerImportCommitRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerImportPreview':
          return CustomerImportPreview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerImportResult':
          return CustomerImportResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerImportRowError':
          return CustomerImportRowError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerLastNotification':
          return CustomerLastNotification.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerLoyaltyCard':
          return CustomerLoyaltyCard.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerLoyaltyCardProgram':
          return CustomerLoyaltyCardProgram.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerLoyaltyReward':
          return CustomerLoyaltyReward.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerMergeRequest':
          return CustomerMergeRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerNotificationEvent':
          
          
        case 'CustomerPackage':
          return CustomerPackage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerPackageItemView':
          return CustomerPackageItemView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerPackagePage':
          return CustomerPackagePage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerPackageStatus':
          
          
        case 'CustomerPaymentPage':
          return CustomerPaymentPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerRef':
          return CustomerRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerReviewPage':
          return CustomerReviewPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerSmsOptions':
          return CustomerSmsOptions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerSmsSendRequest':
          return CustomerSmsSendRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerSmsSendResult':
          return CustomerSmsSendResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerSmsTemplate':
          
          
        case 'CustomerSmsTemplateOption':
          return CustomerSmsTemplateOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerSmsUnavailableReason':
          
          
        case 'CustomerSummary':
          return CustomerSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataDeletionRequestPage':
          return DataDeletionRequestPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataDeletionRequestView':
          return DataDeletionRequestView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataExportRequest':
          return DataExportRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DataExportRequestResult':
          return DataExportRequestResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DaySearchRequest':
          return DaySearchRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DaySearchResult':
          return DaySearchResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DaySearchResultDaysInner':
          return DaySearchResultDaysInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositInstructions':
          return DepositInstructions.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositRefundRequest':
          return DepositRefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositRule':
          return DepositRule.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DepositStatus':
          
          
        case 'DepositView':
          return DepositView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DevicePlatform':
          
          
        case 'DeviceRegistration':
          return DeviceRegistration.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DisplayStatus':
          
          
        case 'ErrorCode':
          
          
        case 'GalleryPhoto':
          return GalleryPhoto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherCancelRequest':
          return GiftVoucherCancelRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherDetail':
          return GiftVoucherDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherListSummary':
          return GiftVoucherListSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherPage':
          return GiftVoucherPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherRedemptionRequest':
          return GiftVoucherRedemptionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherRedemptionView':
          return GiftVoucherRedemptionView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherSaleRequest':
          return GiftVoucherSaleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GiftVoucherStatus':
          
          
        case 'GiftVoucherSummary':
          return GiftVoucherSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleCalendarCallbackRequest':
          return GoogleCalendarCallbackRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleCalendarConnectUrl':
          return GoogleCalendarConnectUrl.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleCalendarConnection':
          return GoogleCalendarConnection.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HintKey':
          
          
        case 'InAppNotification':
          return InAppNotification.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InAppNotificationPage':
          return InAppNotificationPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'IndustryCode':
          
          
        case 'LoyaltyAdjustmentRequest':
          return LoyaltyAdjustmentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyCardProgress':
          return LoyaltyCardProgress.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyEligibleScope':
          
          
        case 'LoyaltyProgram':
          return LoyaltyProgram.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyProgramRewardService':
          return LoyaltyProgramRewardService.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyProgramUpdate':
          return LoyaltyProgramUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyRewardRedemptionRequest':
          return LoyaltyRewardRedemptionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'LoyaltyRewardSummary':
          return LoyaltyRewardSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAccountDeletionResult':
          return ManageAccountDeletionResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAppointmentCreate':
          return ManageAppointmentCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAppointmentCreateDeposit':
          return ManageAppointmentCreateDeposit.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAppointmentCreateItemsInner':
          return ManageAppointmentCreateItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAppointmentCreateNewCustomer':
          return ManageAppointmentCreateNewCustomer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageApproveRequest':
          return ManageApproveRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageAuthResult':
          return ManageAuthResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageCancelRequest':
          return ManageCancelRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageCompleteRequest':
          return ManageCompleteRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageCreateServicesFromTemplates201Response':
          return ManageCreateServicesFromTemplates201Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageCreateServicesFromTemplatesRequest':
          return ManageCreateServicesFromTemplatesRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageCreateServicesFromTemplatesRequestItemsInner':
          return ManageCreateServicesFromTemplatesRequestItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListBranchOverrides200Response':
          return ManageListBranchOverrides200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListBranches200Response':
          return ManageListBranches200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListCustomerAppointments200Response':
          return ManageListCustomerAppointments200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListCustomers200Response':
          return ManageListCustomers200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListRebookDueCustomers200Response':
          return ManageListRebookDueCustomers200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListServiceCategories200Response':
          return ManageListServiceCategories200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListServiceTemplates200Response':
          return ManageListServiceTemplates200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListStaff200Response':
          return ManageListStaff200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageListTimeOff200Response':
          return ManageListTimeOff200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOtpRequest':
          return ManageOtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOverview':
          return ManageOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOverviewPendingApproval':
          return ManageOverviewPendingApproval.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOverviewWalkIns':
          return ManageOverviewWalkIns.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOverviewWeeklyOccupancy':
          return ManageOverviewWeeklyOccupancy.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageOverviewWeeklyOccupancyStaffInner':
          return ManageOverviewWeeklyOccupancyStaffInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageRecordOnboardingEventRequest':
          return ManageRecordOnboardingEventRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageRescheduleRequest':
          return ManageRescheduleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageRescheduleRequestItemsInner':
          return ManageRescheduleRequestItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSession':
          return ManageSession.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSessionBrand':
          return ManageSessionBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSessionMembership':
          return ManageSessionMembership.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSessionSmsCredits':
          return ManageSessionSmsCredits.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSessionUser':
          return ManageSessionUser.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSetStaffServicesRequest':
          return ManageSetStaffServicesRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageSuspension':
          return ManageSuspension.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageToday':
          return ManageToday.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageUser':
          return ManageUser.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageUserList':
          return ManageUserList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageUserUpdate':
          return ManageUserUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ManageWaitlistCreate':
          return ManageWaitlistCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MarkNotificationsReadRequest':
          return MarkNotificationsReadRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MatchVerdict':
          
          
        case 'MeAccountDeletionConfirm':
          return MeAccountDeletionConfirm.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAccountDeletionResult':
          return MeAccountDeletionResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointment':
          return MeAppointment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentBranch':
          return MeAppointmentBranch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentDeposit':
          return MeAppointmentDeposit.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentItem':
          return MeAppointmentItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentPage':
          return MeAppointmentPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentReview':
          return MeAppointmentReview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAppointmentSummary':
          return MeAppointmentSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeAuthResult':
          return MeAuthResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeBranchRef':
          return MeBranchRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeBrand':
          return MeBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeBrandList':
          return MeBrandList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeBrandPackageBadge':
          return MeBrandPackageBadge.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeBrandRef':
          return MeBrandRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeConsent':
          return MeConsent.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeConsentList':
          return MeConsentList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeLanguage':
          
          
        case 'MeLogoutRequest':
          return MeLogoutRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeLoyaltyCard':
          return MeLoyaltyCard.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeMarketingConsentUpdate':
          return MeMarketingConsentUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeMessageChannelUpdate':
          return MeMessageChannelUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeNotification':
          return MeNotification.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeNotificationEvent':
          
          
        case 'MeNotificationPage':
          return MeNotificationPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeNotificationTarget':
          return MeNotificationTarget.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeOtpRequest':
          return MeOtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MePackage':
          return MePackage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MePackageList':
          return MePackageList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MePaymentKind':
          
          
        case 'MePaymentPage':
          return MePaymentPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MePaymentRow':
          return MePaymentRow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MePaymentStatus':
          
          
        case 'MeProfile':
          return MeProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeProfileUpdate':
          return MeProfileUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeRefreshRequest':
          return MeRefreshRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeRescheduleRequest':
          return MeRescheduleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeRescheduleSlotSearch':
          return MeRescheduleSlotSearch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeReview':
          return MeReview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeReviewCreate':
          return MeReviewCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MeSaveBrandRequest':
          return MeSaveBrandRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MembershipRole':
          
          
        case 'MessageChannel':
          
          
        case 'MessageChannels':
          return MessageChannels.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MobileApp':
          
          
        case 'Money':
          return Money.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyCommissionEntry':
          return MyCommissionEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyCommissionSummary':
          return MyCommissionSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyCommissionSummaryNextAccrual':
          return MyCommissionSummaryNextAccrual.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyNotificationPreferences':
          return MyNotificationPreferences.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyProfile':
          return MyProfile.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MyProfileUpdate':
          return MyProfileUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationSettings':
          return NotificationSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationSettingsUpdate':
          return NotificationSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationSettingsUpdateTemplatesInner':
          return NotificationSettingsUpdateTemplatesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationTarget':
          return NotificationTarget.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationTemplateSetting':
          return NotificationTemplateSetting.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OmvilaBankAccount':
          return OmvilaBankAccount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingChecklist':
          return OnboardingChecklist.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingChecklistStepsInner':
          return OnboardingChecklistStepsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OtpChallengeResponse':
          return OtpChallengeResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OtpVerifyRequest':
          return OtpVerifyRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OverviewNoShow':
          return OverviewNoShow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageDefinition':
          return PackageDefinition.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageDefinitionItemsInner':
          return PackageDefinitionItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageItemWrite':
          return PackageItemWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageList':
          return PackageList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageOverview':
          return PackageOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageRedemptionRequest':
          return PackageRedemptionRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageRefundRequest':
          return PackageRefundRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageSaleRequest':
          return PackageSaleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageSessionUsageView':
          return PackageSessionUsageView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageTransferRequest':
          return PackageTransferRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PackageWrite':
          return PackageWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentMethod':
          
          
        case 'PaymentNoticePurpose':
          
          
        case 'PaymentNoticeStatus':
          
          
        case 'PaymentNoticeSummary':
          return PaymentNoticeSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PaymentPurpose':
          
          
        case 'PaymentStatus':
          
          
        case 'PaymentView':
          return PaymentView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingApprovalItem':
          return PendingApprovalItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingApprovalList':
          return PendingApprovalList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PhoneRevealRequest':
          return PhoneRevealRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlanFeatures':
          return PlanFeatures.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlanRef':
          return PlanRef.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PlatformRole':
          
          
        case 'PrivacyNoticeMode':
          
          
        case 'PrivacySettings':
          return PrivacySettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PrivacySettingsStandardNotice':
          return PrivacySettingsStandardNotice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PrivacySettingsUpdate':
          return PrivacySettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Problem':
          return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductCreateRequest':
          return ProductCreateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductDetail':
          return ProductDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductInitialStock':
          return ProductInitialStock.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductLineRequest':
          return ProductLineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductListFilter':
          
          
        case 'ProductListSummary':
          return ProductListSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductPage':
          return ProductPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductReturnLineRequest':
          return ProductReturnLineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductReturnLineView':
          return ProductReturnLineView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductReturnRequest':
          return ProductReturnRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductReturnView':
          return ProductReturnView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductSaleDetail':
          return ProductSaleDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductSaleLineView':
          return ProductSaleLineView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductSaleRequest':
          return ProductSaleRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductSaleStatus':
          
          
        case 'ProductStockMovementKind':
          
          
        case 'ProductStockMovementView':
          return ProductStockMovementView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductStockStatus':
          
          
        case 'ProductSummary':
          return ProductSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProductUpdateRequest':
          return ProductUpdateRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointment':
          return PublicAppointment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentBranch':
          return PublicAppointmentBranch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentBrand':
          return PublicAppointmentBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentCancellation':
          return PublicAppointmentCancellation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentCreate':
          return PublicAppointmentCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentCreateUsePackageItemsInner':
          return PublicAppointmentCreateUsePackageItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentDeposit':
          return PublicAppointmentDeposit.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicAppointmentItemsInner':
          return PublicAppointmentItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicBrand':
          return PublicBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicBrandBranchesInner':
          return PublicBrandBranchesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicBrandRating':
          return PublicBrandRating.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicCatalog':
          return PublicCatalog.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicCatalogCategoriesInner':
          return PublicCatalogCategoriesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicCatalogServicesInner':
          return PublicCatalogServicesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicCatalogStaffInner':
          return PublicCatalogStaffInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicCatalogStaffInnerSurchargesInner':
          return PublicCatalogStaffInnerSurchargesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicLaunchNotificationCreate':
          return PublicLaunchNotificationCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicListMyPackages200Response':
          return PublicListMyPackages200Response.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicOtpRequest':
          return PublicOtpRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicOtpRequestResult':
          return PublicOtpRequestResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicPrivacyNotice':
          return PublicPrivacyNotice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicRescheduleAppointmentRequest':
          return PublicRescheduleAppointmentRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicReviewCreate':
          return PublicReviewCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicReviewInvite':
          return PublicReviewInvite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicReviewInviteBrand':
          return PublicReviewInviteBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicReviewInviteReview':
          return PublicReviewInviteReview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicReviewInviteStaff':
          return PublicReviewInviteStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicSearchRescheduleSlotsRequest':
          return PublicSearchRescheduleSlotsRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicTrialCampaign':
          return PublicTrialCampaign.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicTrialOffer':
          return PublicTrialOffer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistEntry':
          return PublicWaitlistEntry.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistJoin':
          return PublicWaitlistJoin.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistOffer':
          return PublicWaitlistOffer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistOfferBranch':
          return PublicWaitlistOfferBranch.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistOfferBrand':
          return PublicWaitlistOfferBrand.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PublicWaitlistOfferItemsInner':
          return PublicWaitlistOfferItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RebookDueCustomer':
          return RebookDueCustomer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RecurrenceRequest':
          return RecurrenceRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshRequest':
          return RefreshRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegisteredDevice':
          return RegisteredDevice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportOverview':
          return ReportOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportOverviewDailyCollectionsInner':
          return ReportOverviewDailyCollectionsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportOverviewNoShow':
          return ReportOverviewNoShow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReportOverviewOnline':
          return ReportOverviewOnline.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RevealedPhone':
          return RevealedPhone.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewOverview':
          return ReviewOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewOverviewTopStaff':
          return ReviewOverviewTopStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewPage':
          return ReviewPage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewReplyRequest':
          return ReviewReplyRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewView':
          return ReviewView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ReviewViewReply':
          return ReviewViewReply.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoleAccessLevel':
          
          
        case 'RoleMatrix':
          return RoleMatrix.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RoleMatrixRowsInner':
          return RoleMatrixRowsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SegmentView':
          return SegmentView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Service':
          return Service.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceCategory':
          return ServiceCategory.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceCategoryWrite':
          return ServiceCategoryWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceStage':
          return ServiceStage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceTemplate':
          return ServiceTemplate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ServiceWrite':
          return ServiceWrite.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SignupRequest':
          return SignupRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'Slot':
          return Slot.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SlotItemsInner':
          return SlotItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SlotSearchRequest':
          return SlotSearchRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SlotSearchResult':
          return SlotSearchResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SmsOverview':
          return SmsOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SmsOverviewSentThisMonth':
          return SmsOverviewSentThisMonth.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SmsSender':
          return SmsSender.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SmsSenderRequest':
          return SmsSenderRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SmsSenderStatus':
          
          
        case 'StaffCreate':
          return StaffCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffDetail':
          return StaffDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffDetailAllOfWorkingHours':
          return StaffDetailAllOfWorkingHours.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffNotificationEvent':
          
          
        case 'StaffPermissionSettings':
          return StaffPermissionSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffPermissionSettingsUpdate':
          return StaffPermissionSettingsUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffServiceAssignment':
          return StaffServiceAssignment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffSummary':
          return StaffSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffUpdate':
          return StaffUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StockCountLineRequest':
          return StockCountLineRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StockCountLineView':
          return StockCountLineView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StockCountRequest':
          return StockCountRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StockCountResult':
          return StockCountResult.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StockMovementRequest':
          return StockMovementRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionBanner':
          return SubscriptionBanner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionDetail':
          return SubscriptionDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionDetailBranches':
          return SubscriptionDetailBranches.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionDetailStaff':
          return SubscriptionDetailStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionInvoice':
          return SubscriptionInvoice.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionInvoicePage':
          return SubscriptionInvoicePage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionInvoiceStatus':
          
          
        case 'SubscriptionPaymentMethod':
          
          
        case 'SubscriptionPlanList':
          return SubscriptionPlanList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionPlanOption':
          return SubscriptionPlanOption.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionPlanSelection':
          return SubscriptionPlanSelection.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubscriptionStatus':
          
          
        case 'TimeInterval':
          return TimeInterval.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TimeOff':
          return TimeOff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TimeOffCreate':
          return TimeOffCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TimeOffCreated':
          return TimeOffCreated.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayAppointment':
          return TodayAppointment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayCommission':
          return TodayCommission.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayWalkInSummary':
          return TodayWalkInSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TodayWorkingInterval':
          return TodayWorkingInterval.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TokenPair':
          return TokenPair.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TrialCampaignStatus':
          
          
        case 'UndeliveredMessage':
          return UndeliveredMessage.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UnreadNotificationCount':
          return UnreadNotificationCount.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UsablePackageItem':
          return UsablePackageItem.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistEntryStatus':
          
          
        case 'WaitlistEntryView':
          return WaitlistEntryView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistList':
          return WaitlistList.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistOfferRequest':
          return WaitlistOfferRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistOfferStatus':
          
          
        case 'WaitlistOfferView':
          return WaitlistOfferView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistOverview':
          return WaitlistOverview.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistPreferences':
          return WaitlistPreferences.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistTimeWindow':
          
          
        case 'WalkInCreate':
          return WalkInCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalkInQueue':
          return WalkInQueue.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalkInStartRequest':
          return WalkInStartRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalkInStarted':
          return WalkInStarted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WalkInTicketStatus':
          
          
        case 'WalkInTicketView':
          return WalkInTicketView.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WeeklyHours':
          return WeeklyHours.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WeeklyHoursDaysInner':
          return WeeklyHoursDaysInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WorkingHoursOverride':
          return WorkingHoursOverride.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WorkingHoursOverrideCreate':
          return WorkingHoursOverrideCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }