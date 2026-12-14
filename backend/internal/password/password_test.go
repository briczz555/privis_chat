package password

import "testing"

func TestHashAndVerify(t *testing.T) {
	hash, err := Hash("Rahasia12345")
	if err != nil {
		t.Fatalf("hash: %v", err)
	}

	ok, err := Verify(hash, "Rahasia12345")
	if err != nil {
		t.Fatalf("verify: %v", err)
	}
	if !ok {
		t.Fatal("password yang benar harus lolos verifikasi")
	}

	ok, err = Verify(hash, "RahasiaSalah1")
	if err != nil {
		t.Fatalf("verify salah: %v", err)
	}
	if ok {
		t.Fatal("password salah tidak boleh lolos")
	}
}

func TestHashUnikUntukPasswordSama(t *testing.T) {
	first, _ := Hash("Rahasia12345")
	second, _ := Hash("Rahasia12345")

	if first == second {
		t.Fatal("salt acak harus membuat hash berbeda")
	}
}

func TestValidatePolicy(t *testing.T) {
	valid := []string{
		"Rahasia12345",
		"abcdefghij1",
		"P4sswordPanjang",
		"hurufkecil1",
		"spasi di tengah 1",
	}
	for _, input := range valid {
		if err := ValidatePolicy(input); err != nil {
			t.Errorf("%q seharusnya valid: %v", input, err)
		}
	}

	invalid := []string{"pendek1", "tanpaangka", "1234567890", "HanyaHurufTanpaAngka"}
	for _, input := range invalid {
		if err := ValidatePolicy(input); err == nil {
			t.Errorf("%q seharusnya ditolak", input)
		}
	}
}
