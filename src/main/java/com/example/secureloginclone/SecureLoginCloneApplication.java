package com.example.secureloginclone;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class SecureLoginCloneApplication {

	public static void main(String[] args) {
		SpringApplication.run(SecureLoginCloneApplication.class, args);
	}

	@Bean
	public CommandLineRunner demo(UserRepository repository) {
		return (args) -> {
			String rawPassword = "mypassword123";
			String initialHash = Sha256Util.sha256(rawPassword);
			User user = repository.findByUsername("admin");
			if (user == null) {
				user = new User("admin", initialHash);
				repository.save(user);
				System.out.println("User 'admin' created with password 'mypassword123'");
			} else {
				user.setPasswordHash(initialHash);
				repository.save(user);
				System.out.println("User 'admin' updated with password 'mypassword123'");
			}
		};
	}

}
