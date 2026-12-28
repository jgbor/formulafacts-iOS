import SwiftUI

struct DriverInfoCard: View {
    let driver: Driver

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(driver.fullName)
                .font(.title2.weight(.semibold))

            if let code = driver.code {
                Text("Driver code: \(code)")
            }
            if let nationality = driver.nationality {
                Text("Nationality: \(nationality)")
            }
            if let dateOfBirth = driver.dateOfBirth {
                Text("Born: \(born(dateOfBirth))")
            }
            if let number = driver.permanentNumber {
                Text("Number: \(String(number))")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black))
    }

    private func born(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d.M.yyyy"
        return formatter.string(from: date)
    }
}
