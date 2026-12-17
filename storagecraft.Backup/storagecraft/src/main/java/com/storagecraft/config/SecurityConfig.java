package com.storagecraft.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                // Rutas públicas (para invitados / sin sesión)
                .requestMatchers("/", "/items", "/items/consultar", "/reportes/**", "/css/**", "/js/**", "/img/**").permitAll()
                // Rutas que exigen haber iniciado sesión
                .requestMatchers("/items/guardar", "/items/eliminar/**", "/dispositivos/**", "/transacciones/**").authenticated()
                .anyRequest().authenticated()
            )
            .formLogin(login -> login
                .defaultSuccessUrl("/", true) // Redirige al Dashboard tras iniciar sesión
                .permitAll()
            )
            .logout(logout -> logout
                .logoutSuccessUrl("/")
                .permitAll()
            );

        return http.build();
    }

    @Bean
    public InMemoryUserDetailsManager userDetailsService() {
        UserDetails admin = User.withDefaultPasswordEncoder()
                .username("Steve")
                .password("admin123")
                .roles("OPERADOR")
                .build();

        UserDetails user = User.withDefaultPasswordEncoder()
                .username("Alex")
                .password("user123")
                .roles("JUGADOR")
                .build();

        return new InMemoryUserDetailsManager(admin, user);
    }
}