namespace Omvila.Modules.Scheduling.Features.Appointments;

/// <summary>Sözleşme ManageAppointmentCreate.deposit ("Kapora iste", B4).</summary>
/// <param name="Amount">Salonun girdiği tutar (sözleşme Money); verilmezse hizmetlerin kapora ayarından.</param>
internal sealed record ManageAppointmentDeposit(ManageMoneyInput? Amount);
