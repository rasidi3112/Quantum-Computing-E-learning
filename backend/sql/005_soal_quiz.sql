-- Soal quiz untuk kursus yang sudah memiliki materi.
-- Aman dijalankan ulang: soal yang sudah ada tidak ditimpa.
-- Kursus dicari berdasarkan judul; jika judulnya tidak ada, quiznya dilewati.

USE elearning_qc;
SET NAMES utf8mb4;

-- Koreksi kepanjangan QUBO pada materi yang sudah terpasang
UPDATE pelajaran
SET konten_teks = REPLACE(konten_teks, 'Quantum Unconstrained Binary Optimization', 'Quadratic Unconstrained Binary Optimization');

-- Pengenalan Quantum Computing
INSERT IGNORE INTO quiz (id_kursus, judul, deskripsi, nilai_lulus)
SELECT id, 'Quiz Pengenalan Quantum Computing', 'Uji pemahaman Anda tentang qubit dan superposisi.', 70 FROM kursus WHERE judul = 'Pengenalan Quantum Computing';

INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 1, 'Fenomena mekanika kuantum apa yang dimanfaatkan oleh quantum computing?',
  'Superposisi dan entanglement', 'Gravitasi dan inersia', 'Konduksi dan konveksi', 'Difraksi dan refraksi', 'a',
  'Quantum computing memproses informasi dengan memanfaatkan superposisi dan entanglement.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Pengenalan Quantum Computing';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 2, 'Apa perbedaan utama qubit dengan bit klasik?',
  'Qubit hanya bisa bernilai 1', 'Qubit dapat berada dalam superposisi |0⟩ dan |1⟩', 'Qubit selalu lebih kecil ukurannya', 'Qubit tidak dapat diukur', 'b',
  'Bit klasik selalu bernilai 0 atau 1, sedangkan qubit dapat berupa kombinasi keduanya sebelum diukur.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Pengenalan Quantum Computing';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 3, 'Apa yang terjadi saat qubit dalam superposisi diukur?',
  'Superposisinya bertambah kuat', 'Qubit terhapus dari sistem', 'Hasilnya 0 atau 1 dan superposisinya hilang', 'Hasilnya selalu 0,5', 'c',
  'Pengukuran memberi satu hasil klasik, dan state qubit runtuh ke hasil tersebut.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Pengenalan Quantum Computing';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 4, 'Jika |ψ⟩ = α|0⟩ + β|1⟩, berapa peluang hasil pengukuran 1?',
  'α', 'β', '|α|²', '|β|²', 'd',
  'Peluang sebuah hasil adalah kuadrat nilai mutlak amplitudonya, jadi peluang hasil 1 adalah |β|².'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Pengenalan Quantum Computing';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 5, 'Syarat apa yang harus dipenuhi oleh α dan β?',
  'α + β = 0', '|α|² + |β|² = 1', 'α = β', '|α| × |β| = 1', 'b',
  'Total peluang semua hasil harus 1, sehingga |α|² + |β|² = 1.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Pengenalan Quantum Computing';

-- Quantum Gates dan Circuits
INSERT IGNORE INTO quiz (id_kursus, judul, deskripsi, nilai_lulus)
SELECT id, 'Quiz Quantum Gates dan Circuits', 'Uji pemahaman Anda tentang Hadamard dan CNOT.', 70 FROM kursus WHERE judul = 'Quantum Gates dan Circuits';

INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 1, 'Apa hasil Hadamard gate pada |0⟩?',
  '|1⟩', '-|0⟩', '(|0⟩ + |1⟩)/√2', '(|0⟩ - |1⟩)/√2', 'c',
  'H mengubah |0⟩ menjadi superposisi seimbang dengan tanda positif.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Gates dan Circuits';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 2, 'Apa yang terjadi jika Hadamard gate diterapkan dua kali berturut-turut?',
  'State kembali seperti semula', 'State selalu menjadi |1⟩', 'Qubit menjadi entangled', 'Peluangnya menjadi 25% dan 75%', 'a',
  'H adalah kebalikan dari dirinya sendiri, jadi H·H sama dengan identitas.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Gates dan Circuits';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 3, 'Kapan CNOT membalik qubit target?',
  'Selalu', 'Saat qubit control bernilai |0⟩', 'Saat qubit target bernilai |0⟩', 'Saat qubit control bernilai |1⟩', 'd',
  'CNOT menerapkan operasi NOT pada target hanya jika control bernilai |1⟩.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Gates dan Circuits';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 4, 'Apa hasil CNOT pada |10⟩ jika qubit pertama adalah control?',
  '|00⟩', '|11⟩', '|01⟩', '|10⟩', 'b',
  'Control bernilai 1, sehingga target dibalik dari 0 menjadi 1.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Gates dan Circuits';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 5, 'Rangkaian apa yang membuat Bell state dari |00⟩?',
  'H pada qubit pertama, lalu CNOT', 'X pada kedua qubit', 'Z pada qubit pertama, lalu SWAP', 'CNOT saja', 'a',
  'H membuat superposisi, lalu CNOT mengaitkan kedua qubit menjadi (|00⟩ + |11⟩)/√2.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Gates dan Circuits';

-- Quantum Computing Fundamentals
INSERT IGNORE INTO quiz (id_kursus, judul, deskripsi, nilai_lulus)
SELECT id, 'Quiz Quantum Computing Fundamentals', 'Evaluasi materi qubit, entanglement, dan quantum gates.', 70 FROM kursus WHERE judul = 'Quantum Computing Fundamentals';

INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 1, 'Siapa yang pada 1980-an mengusulkan penggunaan sistem kuantum untuk mensimulasikan fenomena kuantum?',
  'Alan Turing', 'Richard Feynman', 'Lov Grover', 'John von Neumann', 'b',
  'Richard Feynman mengusulkan ide simulasi kuantum, lalu David Deutsch merumuskan komputer kuantum universal pada 1985.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 2, 'Pada Bloch sphere, titik kutub utara mewakili state apa?',
  '|1⟩', '|+⟩', '|-⟩', '|0⟩', 'd',
  'Kutub utara adalah |0⟩ dan kutub selatan adalah |1⟩.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 3, 'Jika Bell state |Φ+⟩ diukur dan qubit pertama bernilai 0, berapa nilai qubit kedua?',
  'Pasti 0', 'Pasti 1', 'Acak 50:50', 'Tidak bisa diukur', 'a',
  '|Φ+⟩ = (|00⟩ + |11⟩)/√2, sehingga hasil kedua qubit selalu sama.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 4, 'Apa efek Z gate pada |1⟩?',
  'Menjadi |0⟩', 'Tidak berubah sama sekali', 'Menjadi -|1⟩', 'Menjadi superposisi', 'c',
  'Z adalah phase flip: |0⟩ tetap, sedangkan |1⟩ menjadi -|1⟩.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 5, 'Mengapa quantum gate harus unitary?',
  'Agar bisa menyalin qubit', 'Agar operasinya reversible dan total peluang tetap 1', 'Agar hasil pengukuran selalu 0', 'Agar tidak membutuhkan pendinginan', 'b',
  'Operasi unitary dapat dibalik dan mempertahankan total peluang.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 6, 'Teknologi apa yang digunakan qubit superconducting?',
  'Josephson junction', 'Optical tweezers', 'Polarisasi foton', 'Quantum dot', 'a',
  'Qubit superconducting memakai Josephson junction yang didinginkan hingga sekitar 15 milikelvin.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Computing Fundamentals';

-- Quantum Programming with Cirq
INSERT IGNORE INTO quiz (id_kursus, judul, deskripsi, nilai_lulus)
SELECT id, 'Quiz Quantum Programming with Cirq', 'Evaluasi pemrograman dan simulasi dengan Cirq.', 70 FROM kursus WHERE judul = 'Quantum Programming with Cirq';

INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 1, 'Apa fungsi cirq.Simulator()?',
  'Menjalankan simulasi state vector dari circuit', 'Mengompilasi Python menjadi C++', 'Mengunduh kalibrasi hardware', 'Menggambar grafik tiga dimensi', 'a',
  'cirq.Simulator adalah simulator state vector yang melacak seluruh state kuantum.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Programming with Cirq';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 2, 'Berapa banyak amplitudo kompleks yang disimpan simulator state vector untuk n qubit?',
  'n', '2n', 'n²', '2ⁿ', 'd',
  'Kebutuhan memorinya eksponensial karena ada 2ⁿ basis state.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Programming with Cirq';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 3, 'Simulator mana yang cocok untuk mempelajari noise dan mixed state?',
  'Clifford Simulator', 'DensityMatrixSimulator', 'State vector tanpa pengukuran', 'Kalkulator matriks biasa', 'b',
  'Density matrix dapat mewakili mixed state yang muncul akibat noise.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Programming with Cirq';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 4, 'Apa kegunaan cirq.ParamResolver?',
  'Menghapus moment kosong', 'Menghitung fidelity', 'Mengisi nilai parameter simbolik pada circuit', 'Membekukan circuit', 'c',
  'ParamResolver mengganti simbol, misalnya theta, dengan nilai angka saat circuit dijalankan.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Programming with Cirq';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 5, 'Model noise apa yang mewakili peluruhan T1?',
  'Amplitude damping', 'Phase damping', 'Depolarizing', 'Bit reversal', 'a',
  'Amplitude damping memodelkan hilangnya energi dari |1⟩ ke |0⟩ (T1), sedangkan phase damping memodelkan T2.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Programming with Cirq';

-- Quantum Optimization & QAOA
INSERT IGNORE INTO quiz (id_kursus, judul, deskripsi, nilai_lulus)
SELECT id, 'Quiz Quantum Optimization & QAOA', 'Evaluasi optimisasi kombinatorial dan QAOA.', 70 FROM kursus WHERE judul = 'Quantum Optimization & QAOA';

INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 1, 'Apa tujuan masalah MaxCut?',
  'Mencari rute terpendek', 'Membagi vertex agar jumlah edge yang terpotong maksimal', 'Mewarnai graph dengan dua warna', 'Mengurutkan bobot edge', 'b',
  'MaxCut membagi vertex menjadi dua kelompok dengan jumlah edge antar kelompok sebanyak mungkin.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Optimization & QAOA';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 2, 'Apa kepanjangan QUBO?',
  'Quantum Universal Bit Operation', 'Quadratic Unitary Basis Operator', 'Quadratic Unconstrained Binary Optimization', 'Quantum Uniform Bound Optimization', 'c',
  'QUBO adalah singkatan dari Quadratic Unconstrained Binary Optimization, yaitu meminimalkan fungsi kuadrat dari variabel biner.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Optimization & QAOA';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 3, 'Apa peran komputer klasik dalam QAOA?',
  'Mengoptimalkan parameter γ dan β', 'Menyimpan qubit', 'Menggantikan mixer Hamiltonian', 'Mendinginkan prosesor', 'a',
  'QAOA adalah algoritma hybrid: circuit kuantum dievaluasi, lalu optimizer klasik memperbarui γ dan β.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Optimization & QAOA';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 4, 'State awal apa yang disiapkan pada QAOA standar?',
  '|0⟩ pada semua qubit tanpa gate', 'Bell state', 'GHZ state', '|+⟩ pada semua qubit', 'd',
  'QAOA dimulai dari superposisi seimbang, yaitu |+⟩ pada setiap qubit.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Optimization & QAOA';
INSERT IGNORE INTO soal_quiz (id_quiz, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, jawaban_benar, pembahasan)
SELECT q.id, 5, 'Apa dampak menambah jumlah layer p pada QAOA?',
  'Circuit menjadi lebih pendek', 'Aproksimasi dapat membaik, tetapi circuit lebih dalam dan rentan noise', 'Jumlah qubit berkurang', 'Hasilnya tidak lagi bergantung pada γ dan β', 'b',
  'p yang lebih besar dapat memberi solusi lebih baik, dengan biaya circuit yang lebih dalam.'
FROM quiz q JOIN kursus k ON k.id = q.id_kursus WHERE k.judul = 'Quantum Optimization & QAOA';
