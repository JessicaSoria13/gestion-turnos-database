package com.turnosmedicos.backend.service;

import com.turnosmedicos.backend.dto.TurnoRequestDTO;
import com.turnosmedicos.backend.dto.TurnoResponseDTO;
import com.turnosmedicos.backend.entity.Cobertura;
import com.turnosmedicos.backend.entity.Disponibilidad;
import com.turnosmedicos.backend.entity.Medico;
import com.turnosmedicos.backend.entity.Paciente;
import com.turnosmedicos.backend.entity.Turno;
import com.turnosmedicos.backend.exception.ConflictoException;
import com.turnosmedicos.backend.exception.RecursoNoEncontradoException;
import com.turnosmedicos.backend.repository.BloqueoRepository;
import com.turnosmedicos.backend.repository.CoberturaRepository;
import com.turnosmedicos.backend.repository.DisponibilidadRepository;
import com.turnosmedicos.backend.repository.MedicoRepository;
import com.turnosmedicos.backend.repository.PacienteRepository;
import com.turnosmedicos.backend.repository.TurnoRepository;
import com.turnosmedicos.backend.dto.TurnoCancelacionRequestDTO;
import com.turnosmedicos.backend.enums.DiaSemana;
import com.turnosmedicos.backend.enums.EstadoTurno;
import com.turnosmedicos.backend.exception.DatosInvalidosException;
import com.turnosmedicos.backend.security.UsuarioActual;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalTime;
import java.util.List;

@Service
public class TurnoService {
    private final TurnoRepository turnoRepository;
    private final PacienteRepository pacienteRepository;
    private final MedicoRepository medicoRepository;
    private final DisponibilidadRepository disponibilidadRepository;
    private final CoberturaRepository coberturaRepository;
    private final BloqueoRepository bloqueoRepository;
    private final UsuarioActual usuarioActual;
    private final EmailService emailService;

    public TurnoService(
            TurnoRepository turnoRepository,
            PacienteRepository pacienteRepository,
            MedicoRepository medicoRepository,
            DisponibilidadRepository disponibilidadRepository,
            CoberturaRepository coberturaRepository,
            BloqueoRepository bloqueoRepository,
            UsuarioActual usuarioActual,
            EmailService emailService) {
        this.turnoRepository = turnoRepository;
        this.pacienteRepository = pacienteRepository;
        this.medicoRepository = medicoRepository;
        this.disponibilidadRepository = disponibilidadRepository;
        this.coberturaRepository = coberturaRepository;
        this.bloqueoRepository = bloqueoRepository;
        this.usuarioActual = usuarioActual;
        this.emailService = emailService;
    }

    public List<TurnoResponseDTO> listar() {
        return turnoRepository.findAll().stream()
                .map(this::toResponseDTO)
                .toList();
    }

    public TurnoResponseDTO obtenerPorId(Integer id) {
        Turno turno = turnoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe turno con el id: " + id));
        usuarioActual.verificarPaciente(turno.getPaciente());
        return toResponseDTO(turno);
    }

    // Historial de turnos de un paciente, del más nuevo al más viejo (GDT-99).
    // El ADMINISTRADOR ve el de cualquier paciente; un PACIENTE, solo el suyo.
    public List<TurnoResponseDTO> listarPorPaciente(Integer idPaciente) {
        Paciente paciente = pacienteRepository.findById(idPaciente)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe el paciente con id " + idPaciente));
        usuarioActual.verificarPaciente(paciente);

        return turnoRepository.findByPacienteIdOrderByFechaDescHoraDesc(idPaciente).stream()
                .map(this::toResponseDTO)
                .toList();
    }

    // El token solo trae el dni, no el id de paciente: lo resuelve a partir
    // del dni del usuario autenticado (igual que PacienteService.obtenerPropio).
    public List<TurnoResponseDTO> misTurnos() {
        String dni = usuarioActual.dni();
        Paciente paciente = pacienteRepository.findByDni(dni)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe un paciente asociado al dni " + dni));

        return turnoRepository.findByPacienteIdOrderByFechaDescHoraDesc(paciente.getId()).stream()
                .map(this::toResponseDTO)
                .toList();
    }

    public TurnoResponseDTO cancelar(Integer id, TurnoCancelacionRequestDTO request) {
        Turno turno = turnoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe turno con el id: " + id));
        usuarioActual.verificarPaciente(turno.getPaciente());

        if (turno.getEstado() != EstadoTurno.CONFIRMADO) {
            throw new ConflictoException("Solo se puede cancelar un turno en estado CONFIRMADO");
        }

        // Quién cancela sale del rol del token, no del body: el ADMINISTRADOR
        // (médico o su secretaria) cancela del lado del médico -> regla 6.
        boolean canceladoPorMedico = usuarioActual.esAdministrador();
        if (canceladoPorMedico && (request.motivoCancelacion() == null || request.motivoCancelacion().isBlank())) {
            throw new DatosInvalidosException("El motivo de cancelación es obligatorio cuando cancela el médico");
        }

        turno.setEstado(EstadoTurno.CANCELADO);
        turno.setMotivoCancelacion(request.motivoCancelacion());

        // GDT-127: si cancela el paciente, el horario se libera para otro paciente.
        // Si cancela el consultorio, el horario queda tomado (el médico no puede atender),
        // salvo que pida liberarlo con liberarHorario = true.
        turno.setBloqueaHorario(canceladoPorMedico && !Boolean.TRUE.equals(request.liberarHorario()));

        // GDT-120: avisa al paciente por email. Si el envío falla, la
        // cancelación igual queda guardada (EmailService solo lo registra en el log).
        Turno cancelado = turnoRepository.save(turno);
        emailService.enviarCorreoCancelacion(cancelado);
        return toResponseDTO(cancelado);
    }

    public TurnoResponseDTO crear(TurnoRequestDTO request) {
        Paciente paciente = pacienteRepository.findById(request.idPaciente())
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe paciente con el id: " + request.idPaciente()));
        usuarioActual.verificarPaciente(paciente);
        if (!paciente.getActivo()) {
            throw new ConflictoException("El paciente " + request.idPaciente() + " está dado de baja");
        }

        Medico medico = medicoRepository.findById(request.idMedico())
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe médico con el id: " + request.idMedico()));
        if (!medico.getActivo()) {
            throw new ConflictoException("El médico " + request.idMedico() + " está dado de baja");
        }

        Disponibilidad disponibilidad = disponibilidadRepository.findById(request.idDisponibilidad())
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe disponibilidad con el id: " + request.idDisponibilidad()));

        if (!disponibilidad.getActivo()) {
            throw new ConflictoException("La disponibilidad indicada está dada de baja");
        }
        if (!disponibilidad.getMedico().getId().equals(medico.getId())) {
            throw new ConflictoException("La disponibilidad indicada no pertenece al médico");
        }

        DiaSemana diaDeLaFecha = DiaSemana.values()[request.fecha().getDayOfWeek().getValue() - 1];
        if (disponibilidad.getDiaSemana() != diaDeLaFecha) {
            throw new ConflictoException("La fecha no coincide con el día de la disponibilidad indicada");
        }

        LocalTime horaInicio = disponibilidad.getHoraInicio();
        LocalTime horaFin = disponibilidad.getHoraFin();
        if (request.hora().isBefore(horaInicio) || !request.hora().isBefore(horaFin)) {
            throw new ConflictoException("El horario está fuera de la disponibilidad del médico");
        }
        long minutosDesdeInicio = Duration.between(horaInicio, request.hora()).toMinutes();
        if (minutosDesdeInicio % disponibilidad.getDuracionTurnoMin() != 0) {
            throw new ConflictoException("El horario no coincide con turnos de " + disponibilidad.getDuracionTurnoMin() + " minutos");
        }

        // Regla 4: no se asigna un turno dentro de un bloqueo activo del médico
        if (bloqueoRepository.existsByMedicoIdAndActivoTrueAndFechaDesdeLessThanEqualAndFechaHastaGreaterThanEqual(
                medico.getId(), request.fecha(), request.fecha())) {
            throw new ConflictoException("El médico no atiende en esa fecha (bloqueo)");
        }

        Cobertura cobertura = null;
        if (request.idCobertura() != null) {
            cobertura = coberturaRepository.findById(request.idCobertura())
                    .orElseThrow(() -> new RecursoNoEncontradoException("No existe cobertura: " + request.idCobertura()));
            if (!cobertura.getPaciente().getId().equals(paciente.getId())) {
                throw new ConflictoException("La cobertura indicada no pertenece al paciente");
            }
            if (!cobertura.getActivo()) {
                throw new ConflictoException("La cobertura indicada está dada de baja");
            }
        }

        if (turnoRepository.existsByMedicoIdAndFechaAndHoraAndEstadoNot(
                request.idMedico(), request.fecha(), request.hora(), EstadoTurno.CANCELADO)) {
            throw new ConflictoException("El médico ya tiene turno asignado en ese horario");
        }
        if (turnoRepository.existsByMedicoIdAndFechaAndHoraAndBloqueaHorarioTrue(
                request.idMedico(), request.fecha(), request.hora())) {
            throw new ConflictoException("El médico no atiende en ese horario");
        }

        Turno turno = Turno.builder()
                .paciente(paciente)
                .medico(medico)
                .disponibilidad(disponibilidad)
                .cobertura(cobertura)
                .fecha(request.fecha())
                .hora(request.hora())
                .motivoConsulta(request.motivoConsulta())
                .build();

        return toResponseDTO(turnoRepository.save(turno));
    }

    private TurnoResponseDTO toResponseDTO(Turno turno) {
        return new TurnoResponseDTO(
                turno.getId(),
                turno.getPaciente().getId(),
                turno.getMedico().getId(),
                turno.getDisponibilidad().getId(),
                turno.getCobertura() != null ? turno.getCobertura().getId() : null,
                turno.getFecha(),
                turno.getHora(),
                turno.getEstado(),
                turno.getMotivoConsulta(),
                turno.getMotivoCancelacion()
        );
    }
}