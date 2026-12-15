package com.turnosmedicos.backend.dto;

import jakarta.validation.constraints.Size;

// Quién cancela (paciente o médico) no viaja en el body: lo decide el backend
// según el rol del token (ver TurnoService.cancelar). El motivo es opcional
// para el PACIENTE y obligatorio para el ADMINISTRADOR (regla 6).
//
// liberarHorario (GDT-127, opcional): solo cuenta cuando cancela el ADMINISTRADOR.
// Por defecto el horario queda tomado, porque si cancela el consultorio es que el médico
// no puede atender a esa hora. Con true se vuelve a ofrecer a otros pacientes
// (por ejemplo, si el paciente avisó por teléfono que no viene).
// Cuando cancela el PACIENTE el horario se libera siempre y este campo se ignora.
public record TurnoCancelacionRequestDTO(
        @Size(max = 255)
        String motivoCancelacion,

        Boolean liberarHorario
){
}
