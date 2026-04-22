# 🚀 Pipeline CI/CD Spring Boot - Proiect Fii Practic 2026

Acest proiect demonstrează implementarea unui flux complet de **Continuous Integration** și **Continuous Deployment** pentru o aplicație Java Spring Boot, automatizând procesul de la scrierea codului până la rularea în producție pe un server dedicat.

---

## 📂 Structura Proiectului

Proiectul este organizat pentru a integra codul sursă cu instrucțiunile de infrastructură (Infrastructure as Code):

* **`/src`**: Codul sursă Java al aplicației Spring Boot.
* **`Dockerfile`**: Rețeta pentru crearea imaginii Docker (bazată pe `eclipse-temurin:11`).
* **`.gitlab-ci.yml`**: Configurația Pipeline-ului GitLab (etapele de Build, Push și Deploy).
* **`deploy.yml`**: Playbook Ansible pentru gestionarea containerelor pe serverul de aplicații.
* **`inventory.ini`**: Fișierul de inventar Ansible care definește serverul `app.fiipractic.lan`.

### 🖼️ Diagrama de Arhitectură


---

## 🛠️ Pipeline-ul CI/CD

Fluxul este împărțit în două etape principale (stages), rulate pe un **Runner de tip Shell** instalat pe mașina GitLab:

1.  **Stage: Build**
    * Se autentifică în **GitLab Container Registry**.
    * Construiește imaginea Docker folosind tag-ul unic al commit-ului (`$CI_COMMIT_SHORT_SHA`).
    * Urcă (Push) imaginea în registrul privat GitLab.
2.  **Stage: Deploy**
    * Utilizează **Ansible** pentru a se conecta prin SSH la mașina `app.fiipractic.lan`.
    * Mapează portul 8080 pentru acces public.
    * Implementează o logică de "clean deployment" (șterge containerele și imaginile vechi înainte de lansare).

---

## 🌋 Dificultăți Întâmpinate & Rezolvări

Drumul către un pipeline "verde" a venit cu o serie de provocări tehnice:

### 1. 🔐 Certificate SSL și HTTPS
Configurarea GitLab pe un domeniu local (`.lan`) a generat erori de încredere SSL.
* **Rezolvare**: Am configurat certificatele auto-semnate în `gitlab.rb` și am instruit runner-ul să lucreze în modul securizat, mapând corect endpoint-ul de registry.

### 2. 🐋 Permisiuni Docker (Socket Access)
Inițial, Runner-ul nu putea rula comenzi Docker, primind "Permission Denied".
* **Rezolvare**: Am adăugat utilizatorul `gitlab-runner` în grupul de sistem `docker` și am restartat serviciul pentru a permite execuția comenzilor fără `sudo`.

### 3. 🌐 Rezoluția numelui (DNS local)
Mașina de producție nu știa unde se află serverul de GitLab, cauzând erori de tip `no such host`.
* **Rezolvare**: Editarea manuală a fișierului `/etc/hosts` pe ambele mașini. O dificultate suplimentară a fost un typo (folosirea `.app` în loc de `.lan`), corectat ulterior pentru a permite descărcarea imaginii.

### 4. 📦 Imaginea de bază Java
Imaginea standard `openjdk:11` a dat erori de tip "Not Found" sau incompatibilitate de arhitectură (ARM64).
* **Rezolvare**: Am trecut la `eclipse-temurin:11-jdk`, o imagine modernă și stabilă care suportă nativ arhitecturile noi.

### 5. 🐍 Conflictul de librării Python (`requests`)
O actualizare a librăriei `requests` (2.32.0) a stricat modulele de Docker din Ansible.
* **Rezolvare**: Am forțat un downgrade la `requests==2.31.0` pe mașina de destinație pentru a păstra compatibilitatea cu schema `http+docker`.

### 6. 🔑 Verificarea Host-ului SSH
SSH-ul bloca conexiunea automatizată cerând confirmarea manuală a amprentei serverului (`Host key verification failed`).
* **Rezolvare**: Am setat variabila de mediu `ANSIBLE_HOST_KEY_CHECKING=False` în pipeline pentru a permite execuția non-interactivă.

---

## 🏆 Concluzii
Acest proiect a demonstrat că DevOps nu înseamnă doar scrierea de scripturi, ci și înțelegerea profundă a rețelelor, a permisiunilor de sistem și a compatibilităților dintre biblioteci software. Rezultatul final este un sistem care livrează cod verificat și împachetat în mai puțin de 2 minute.
